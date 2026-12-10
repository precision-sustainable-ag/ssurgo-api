"""Run from OSGeo4W Python; uses stdlib SQLite plus ogr2ogr and psql on PATH."""
import argparse, hashlib, json, os, re, shutil, sqlite3, subprocess, sys
from pathlib import Path

SPATIAL = {'mupolygon':'MULTIPOLYGON','sapolygon':'MULTIPOLYGON',
           'muline':'MULTILINESTRING','featline':'MULTILINESTRING',
           'mupoint':'POINT','featpoint':'POINT'}

def ident(s):
    return '"'+s.replace('"','""')+'"'

def pg(sql):
    return subprocess.check_output(['psql','-X','-w','-At','-v','ON_ERROR_STOP=1','-c',sql],text=True).strip()

def digest(values):
    h=hashlib.sha256(); n=0
    for v in values:
        h.update((str(int(v))+'\n').encode('ascii')); n+=1
    return n,h.hexdigest()

def pg_digest(table, fid):
    sql=f'COPY (SELECT {ident(fid)} FROM {table} ORDER BY {ident(fid)}) TO STDOUT'
    with subprocess.Popen(['psql','-X','-w','-qAt','-v','ON_ERROR_STOP=1','-c',sql],stdout=subprocess.PIPE,text=True) as p:
        try: result=digest(p.stdout)
        except BaseException:
            p.kill(); raise
        if p.wait(): raise RuntimeError('PostgreSQL key verification failed')
    return result

def main():
    ap=argparse.ArgumentParser(); ap.add_argument('gpkg',type=Path); ap.add_argument('schema'); ap.add_argument('previous'); ap.add_argument('--plan',action='store_true'); a=ap.parse_args()
    s,o=a.schema,a.previous
    if not re.fullmatch(r'ssurgo20\d{2}',s) or not (o=='public' or re.fullmatch(r'ssurgo20\d{2}',o)) or s==o: raise ValueError('Use distinct year-specific destination and previous schemas (previous may be public).')
    if o!='public' and int(s[-4:])<=int(o[-4:]): raise ValueError('Destination must be newer than previous schema.')
    if not a.gpkg.is_file(): raise ValueError('GeoPackage not found')
    for tool in ('ogrinfo','ogr2ogr','psql'):
        if not shutil.which(tool): raise RuntimeError(tool+' not on PATH')
    if os.getenv('PGDATABASE')!='ssurgo': raise ValueError('Expected PGDATABASE=ssurgo')
    # GDAL's actual layer listing avoids importing internal GeoPackage bookkeeping.
    info=json.loads(subprocess.check_output(['ogrinfo','-ro','-json','-al','-so','-nocount','-noextent',str(a.gpkg)],text=True,encoding='utf-8'))
    layers=[x['name'] for x in info['layers']]
    with sqlite3.connect(a.gpkg.resolve().as_uri()+'?mode=ro',uri=True) as db:
        geom={r[0]:(r[1],r[2]) for r in db.execute('SELECT table_name,geometry_type_name,srs_id FROM gpkg_geometry_columns')}
        if set(geom)!=set(SPATIAL) or not set(SPATIAL)<=set(layers): raise ValueError(f'Unexpected spatial layers: {geom}')
        if any(v[1]!=4326 for v in geom.values()): raise ValueError('Unexpected source SRID; inspect before importing')
        if not {'mapunit','component','chorizon','legend','sacatalog','mdstatidxmas','mdstatidxdet','mdstatrshipdet'}<=set(layers): raise ValueError('Required SSURGO layers missing')
        jobs=[]
        dest=f'PG:dbname=ssurgo active_schema={s} schemas={s}'
        for name in sorted(layers,key=lambda x:(x in SPATIAL,x)):
            if not re.fullmatch(r'[a-z][a-z0-9_]*',name): raise ValueError(f'Unexpected layer name: {name}')
            cols=list(db.execute(f'PRAGMA table_info({ident(name)})'))
            pk=[r for r in cols if r[5]]
            fid=pk[0][1] if len(pk)==1 and pk[0][2].upper()=='INTEGER' else None
            cmd=['ogr2ogr','-f','PostgreSQL',dest,str(a.gpkg),name,'--config','OGR2OGR_USE_ARROW_API','NO','--config','PG_USE_COPY','YES','-lco','FID64=YES','-gt','65536','-progress']
            explode=False
            if name in SPATIAL:
                explode=name=='mupolygon' or (SPATIAL[name]=='POINT' and geom[name][0].upper()=='MULTIPOINT')
                cmd+=['-unsetFid','-nlt',SPATIAL[name],'-lco','FID=objectid','-lco','GEOMETRY_NAME=shape','-lco','SPATIAL_INDEX=NONE']
                if explode: cmd+=['-explodecollections']
            else:
                if not fid: raise ValueError(f'{name}: no single INTEGER primary key; inspect before import')
                if not re.fullmatch(r'[a-z][a-z0-9_]*',fid): raise ValueError(f'Unexpected FID: {fid}')
                cmd+=['-preserve_fid','-lco',f'FID={fid}']
            jobs.append((name,fid,explode,cmd))
        print(f'{len(jobs)} layers; destination {s}; previous {o}',flush=True)
        if a.plan:
            for _,_,_,cmd in jobs: print(subprocess.list2cmdline(cmd))
            return
        if pg(f"SELECT count(*) FROM pg_namespace WHERE nspname IN ('{s}','{o}')")!='2': raise ValueError('Both schemas must already exist')
        if pg(f"SELECT count(*) FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace WHERE n.nspname='{s}'")!='0': raise ValueError('Destination schema must be empty; no overwrite or resume permitted')
        report=Path(f'{s}-import-report.json'); results=[]
        for name,fid,explode,cmd in jobs:
            print(f'\n=== {name} ===',flush=True); subprocess.run(cmd,check=True)
            table=f'{ident(s)}.{ident(name)}'
            source_count=db.execute(f'SELECT count(*) FROM {ident(name)}').fetchone()[0]
            dest_count=int(pg(f'SELECT count(*) FROM {table}'))
            if (not explode and source_count!=dest_count) or (explode and dest_count<source_count): raise RuntimeError(f'{name}: unexpected counts {source_count}, {dest_count}')
            row={'table':name,'source_rows':source_count,'destination_rows':dest_count,'exploded':explode}
            if name not in SPATIAL:
                src=digest(r[0] for r in db.execute(f'SELECT {ident(fid)} FROM {ident(name)} ORDER BY {ident(fid)}'))
                dst=pg_digest(table,fid)
                if src!=dst: raise RuntimeError(f'{name}: FID key set mismatch')
                row.update(fid=fid,key_sha256=src[1],keys_verified=True)
            else:
                # Verify source-to-destination distinct SSURGO relationship keys, not generated objectids.
                key={'mupolygon':'mukey','muline':'mukey','mupoint':'mukey','sapolygon':'lkey','featline':'featkey','featpoint':'featkey'}[name]
                src=digest(r[0] for r in db.execute(f'SELECT DISTINCT {ident(key)} FROM {ident(name)} WHERE {ident(key)} IS NOT NULL ORDER BY CAST({ident(key)} AS INTEGER)'))
                sql=f'COPY (SELECT DISTINCT {ident(key)}::bigint AS k FROM {table} WHERE {ident(key)} IS NOT NULL ORDER BY k) TO STDOUT'
                with subprocess.Popen(['psql','-X','-w','-qAt','-v','ON_ERROR_STOP=1','-c',sql],stdout=subprocess.PIPE,text=True) as p:
                    dst=digest(p.stdout)
                    if p.wait(): raise RuntimeError('Spatial key query failed')
                if src!=dst: raise RuntimeError(f'{name}: spatial relationship key set mismatch')
                row.update(key=key,key_sha256=src[1],keys_verified=True)
            results.append(row); report.write_text(json.dumps({'source':str(a.gpkg),'schema':s,'complete':False,'tables':results},indent=2))
        report.write_text(json.dumps({'source':str(a.gpkg),'schema':s,'complete':True,'tables':results},indent=2)); print('Import and source-key checks complete:',report)

if __name__=='__main__':
    try: main()
    except Exception as e: print(f'FAILED: {e}',file=sys.stderr); sys.exit(1)
