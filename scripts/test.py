"""HTTP smoke tests; optional second argument is previous-release base URL."""
import json, sys, time, urllib.request, urllib.parse

def request(base,path,body=None):
    url=base.rstrip('/')+'/'+path.lstrip('/')
    req=urllib.request.Request(url,data=None if body is None else json.dumps(body).encode(),headers={'Accept':'application/json',**({'Content-Type':'application/json'} if body is not None else {})})
    t=time.monotonic()
    with urllib.request.urlopen(req,timeout=120) as r:
        if r.status!=200: raise ValueError(f'HTTP {r.status}')
        raw=r.read().decode('utf-8'); elapsed=time.monotonic()-t
    return raw,elapsed

def query(**params): return '?'+urllib.parse.urlencode(params)
def rows(raw):
    x=json.loads(raw)
    if not isinstance(x,list) or not all(isinstance(r,dict) for r in x): raise ValueError('Expected JSON array of objects')
    return x

def nonempty(x):
    if not x: raise ValueError('Expected nonempty response')

def types(x, keys=(), numbers=()):
    nonempty(x)
    for r in x:
        for k in keys:
            if k not in r or (r[k] is not None and not isinstance(r[k],str)): raise ValueError(f'{k}: expected string/null')
        for k in numbers:
            if k not in r or (r[k] is not None and type(r[k]) not in (int,float)): raise ValueError(f'{k}: expected number/null')

def main():
    base=sys.argv[1]; previous=sys.argv[2] if len(sys.argv)>2 else ''
    point={'lat':34.835282982706104,'lon':-93.799184581132}
    cases=[]
    def add(name,path,check=nonempty,body=None): cases.append((name,path,check,body))
    for server in ('psa','usda'):
        add(f'root {server}',query(**point,server=server),lambda x:types(x,('mukey','cokey','chkey'),('comppct_r','hzdept_r','hzdepb_r')))
        add(f'polygon {server}','polygon'+query(**point,server=server),lambda x:types(x,('mukey','polygon'),('lat','lon')))
        add(f'vegspec {server}','vegspec'+query(**point,server=server),lambda x:types(x,('mukey','cokey'),('comppct_r','hzdept_r','hzdepb_r')))
        def empty(x):
            if x!=[]: raise ValueError('Expected empty array')
        add(f'ocean {server}',query(lat=35,lon=-60,server=server),empty)
    for name,lat,lon in [('Georgia',33.95,-83.45),('Iowa',42,-93),('Hawaii',19.70,-155.10),('Puerto Rico',18.25,-66.50)]: add(name,query(lat=lat,lon=lon))
    add('mukey',query(mukey='566308'))
    add('multiple mukeys',query(mukey='566308,2578668'))
    add('polygon intersection',query(polygon='-79.001 34.999,-78.999 34.999,-78.999 35.001,-79.001 35.001,-79.001 34.999'))
    add('major',query(mukey='566308',component='major'))
    def maximum(x):
        types(x,('mukey','cokey'),('comppct_r',)); groups={}
        for r in x:
            if r['comppct_r'] is None: raise ValueError('Null maximum')
            groups.setdefault(r['mukey'],set()).add(r['comppct_r'])
        if any(len(v)!=1 for v in groups.values()): raise ValueError('Unequal percentages for same mukey')
    add('max PSA',query(mukey='566308',component='max',server='psa'),maximum)
    add('max USDA',query(mukey='566308',component='max',server='usda'),maximum)
    add('optional category',query(mukey='566308',categories='clear muaggatt'))
    add('mapunits','mapunits',lambda x:types(x,('mukey','compname'),('comppct_r','lat','lon')),{'points':[{'lat':34,'lon':-83},{'lat':35,'lon':-79},{'lat':42,'lon':-93}]})
    failures=0
    for name,path,check,body in cases:
        try:
            raw,elapsed=request(base,path,body); x=rows(raw); check(x); print(f'PASS {name}: {len(x)} rows, {elapsed:.2f}s',flush=True)
        except Exception as e: failures+=1; print(f'FAIL {name}: {e}',flush=True)
    try:
        raw,elapsed=request(base,query(mukey='566308',output='query'))
        if 'select' not in raw.lower(): raise ValueError('Expected SQL output')
        print(f'PASS generated SQL: {elapsed:.2f}s')
    except Exception as e: failures+=1; print(f'FAIL generated SQL: {e}')
    if previous:
        try:
            a,ta=request(base,query(**point)); b,tb=request(previous,query(**point)); a,b=rows(a),rows(b); nonempty(a); nonempty(b)
            def shape(x):
                d={}
                for r in x:
                    for k,v in r.items():
                        d.setdefault(k,set())
                        if v is not None: d[k].add('number' if type(v) in (int,float) else type(v).__name__)
                return d
            aa,bb=shape(a),shape(b)
            print(f'Comparison: target {len(a)} rows/{ta:.2f}s; previous {len(b)} rows/{tb:.2f}s')
            print('Added fields:',sorted(aa.keys()-bb.keys()),'Removed fields:',sorted(bb.keys()-aa.keys()))
            diffs=[(k,aa[k],bb[k]) for k in aa.keys() & bb.keys() if aa[k] and bb[k] and aa[k]!=bb[k]]
            for d in diffs: print('TYPE DIFFERENCE:',d)
            if diffs or aa.keys()!=bb.keys(): failures+=1
        except Exception as e: failures+=1; print('FAIL comparison:',e)
    print(f'{failures} failed checks. Review legitimate annual data changes before deployment.')
    return int(bool(failures))
if __name__=='__main__': sys.exit(main())
