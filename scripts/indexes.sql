\ir _guard.sql
\echo 'Index plan: current USDA metadata, plus required API lookup indexes.'
CREATE TEMP TABLE index_plan AS
SELECT lower(m.tabphyname) AS tbl, lower(m.idxphyname) AS idx,
 lower(btrim(m.uniqueindex::text)) IN ('yes','true','1','y','-1','t') AS is_unique,
 array_agg(lower(d.colphyname::text) ORDER BY d.idxcolsequence::integer) AS cols
FROM :"target".mdstatidxmas m JOIN :"target".mdstatidxdet d USING(tabphyname,idxphyname)
WHERE lower(m.idxphyname) NOT LIKE 'si\_%' ESCAPE '\'
 AND lower(m.idxphyname)<>'di_sdvattribute_13243'
GROUP BY m.tabphyname,m.idxphyname,m.uniqueindex;
SELECT NOT EXISTS (SELECT 1 FROM :"target".mdstatidxmas WHERE lower(btrim(uniqueindex::text)) NOT IN ('yes','true','1','y','-1','t','no','false','0','n','f') OR uniqueindex IS NULL) AS flags_ok \gset
\if :flags_ok
\else
  \echo 'Unrecognized uniqueindex values; inspect metadata before proceeding.'
  SELECT 1/0;
\endif
-- 2026 baseline recovered from the actual generated index statements.
CREATE TEMP TABLE baseline_indexes(tbl text,idx text);
INSERT INTO baseline_indexes VALUES
('chaashto','di_chaashto_73'),
('chconsistence','di_chconsistence_6989'),
('chdesgnsuffix','di_chdesgnsuffix_78'),
('chstruct','di_chstruct_6991'),
('chtext','di_chtext_152'),
('chtexturemod','di_chtexturemod_94'),
('chunified','di_chunified_95'),
('codiagfeatures','di_codiagfeatures_37'),
('coecoclass','di_coecoclass_7582'),
('coeplants','di_coeplants_40'),
('coerosionacc','di_coerosionacc_2006'),
('coforprod','di_coforprod_2289'),
('coforprodo','di_coforprodo_2297'),
('cogeomordesc','di_cogeomordesc_2004'),
('cohydriccriteria','di_cohydriccriteria_7662'),
('cointerp','di_cointerp_7729'),
('cointerp','di_cointerp_7730'),
('copm','di_copm_2008'),
('copwindbreak','di_copwindbreak_60'),
('cosurffrags','di_cosurffrags_67'),
('cosurfmorphgc','di_cosurfmorphgc_2569'),
('cosurfmorphhpp','di_cosurfmorphhpp_2573'),
('cosurfmorphmr','di_cosurfmorphmr_2574'),
('cosurfmorphss','di_cosurfmorphss_2576'),
('cotaxfmmin','di_cotaxfmmin_2012'),
('cotext','di_cotext_151'),
('cotreestomng','di_cotreestomng_61'),
('cotxfmother','di_cotxfmother_70'),
('distinterpmd','di_distinterpmd_5475'),
('distlegendmd','di_distlegendmd_5479'),
('featdesc','di_featdesc_13237'),
('featdesc','uc_featdesc_12250'),
('featline','di_featline_13224'),
('featline','di_featline_13241'),
('featpoint','di_featpoint_13227'),
('featpoint','di_featpoint_13242'),
('laoverlap','di_laoverlap_232'),
('legendtext','di_legendtext_239'),
('mdstatdomdet','uc_mdstatdomdet_4565'),
('mdstatidxdet','uc_mdstatidxdet_4548'),
('mdstatrshipmas','di_mdstatrshipmas_4567'),
('mdstattabcols','di_mdstattabcols_7685'),
('mdstattabcols','uc_mdstattabcols_4547'),
('mdstattabcols','uc_mdstattabcols_4563'),
('mdstattabcols','uc_mdstattabcols_7665'),
('mdstattabs','uc_mdstattabs_4560'),
('mdstattabs','uc_mdstattabs_7594'),
('mdstattabs','uc_mdstattabs_7664'),
('month','uc_month_12296'),
('muaoverlap','di_muaoverlap_158'),
('muaoverlap','di_muaoverlap_29'),
('mucropyld','di_mucropyld_7580'),
('muline','di_muline_13214'),
('muline','di_muline_13232'),
('mupoint','di_mupoint_13215'),
('mupoint','di_mupoint_13239'),
('mutext','di_mutext_149'),
('sacatalogmbr','di_sacatalogmbr_13246'),
('sainterp','di_sainterp_12255'),
('sainterp','uc_sainterp_12254'),
('sapolygon','di_sapolygon_13219'),
('sapolygon','di_sapolygon_13235'),
('sdvalgorithm','uc_sdvalgorithm_12263'),
('sdvalgorithm','uc_sdvalgorithm_13204'),
('sdvattribute','uc_sdvattribute_12301'),
('sdvfolderattribute','uc_sdvfolderattribute_13244');
SELECT 'missing from new metadata' AS status,b.* FROM baseline_indexes b
WHERE NOT EXISTS (SELECT 1 FROM index_plan i WHERE i.tbl=b.tbl AND i.idx=b.idx)
UNION ALL SELECT 'new metadata index',i.tbl,i.idx FROM index_plan i
WHERE NOT EXISTS (SELECT 1 FROM baseline_indexes b WHERE b.tbl=i.tbl AND b.idx=i.idx);
-- Required API lookups, supplement USDA definitions. Prefixes of existing indexes are sufficient for nonunique lookups.
INSERT INTO index_plan VALUES
('component','component_mukey_idx',false,ARRAY['mukey']),
('component','component_cokey_idx',false,ARRAY['cokey']),
('mapunit','mapunit_mukey_idx',false,ARRAY['mukey']),
('mapunit','mapunit_lkey_idx',false,ARRAY['lkey']),
('legend','legend_areasymbol_idx',false,ARRAY['areasymbol']),
('legend','legend_lkey_idx',false,ARRAY['lkey']),
('sacatalog','sacatalog_areasymbol_idx',false,ARRAY['areasymbol']),
('chorizon','chorizon_cokey_idx',false,ARRAY['cokey']),
('chorizon','chorizon_chkey_idx',false,ARRAY['chkey']),
('chpores','chpores_chkey_idx',false,ARRAY['chkey']),
('chstructgrp','chstructgrp_chkey_idx',false,ARRAY['chkey']),
('chtexturegrp','chtexturegrp_chkey_idx',false,ARRAY['chkey']),
('chtexturegrp','chtexturegrp_chtgkey_idx',false,ARRAY['chtgkey']),
('chtexture','chtexture_chtgkey_idx',false,ARRAY['chtgkey']),
('copmgrp','copmgrp_cokey_idx',false,ARRAY['cokey']),
('corestrictions','corestrictions_cokey_idx',false,ARRAY['cokey']),
('mupolygon','mupolygon_mukey_idx',false,ARRAY['mukey']),
('mupolygon','mupolygon_areasymbol_idx',false,ARRAY['areasymbol']),
('cocanopycover','cocanopycover_cokey_idx',false,ARRAY['cokey']),
('cocropyld','cocropyld_cokey_idx',false,ARRAY['cokey']),
('comonth','comonth_cokey_idx',false,ARRAY['cokey']),
('comonth','comonth_comonthkey_idx',false,ARRAY['comonthkey']),
('cosoilmoist','cosoilmoist_comonthkey_idx',false,ARRAY['comonthkey']),
('cosoiltemp','cosoiltemp_comonthkey_idx',false,ARRAY['comonthkey']);
-- Check metadata columns before building any index. Stop on a changed or missing column.
SELECT p.tbl,p.idx,c.col FROM index_plan p CROSS JOIN LATERAL unnest(p.cols) c(col)
WHERE NOT EXISTS (SELECT 1 FROM information_schema.columns x WHERE x.table_schema=:'target' AND x.table_name=p.tbl AND x.column_name=c.col);
SELECT NOT EXISTS (SELECT 1 FROM index_plan p CROSS JOIN LATERAL unnest(p.cols) c(col)
WHERE NOT EXISTS (SELECT 1 FROM information_schema.columns x WHERE x.table_schema=:'target' AND x.table_name=p.tbl AND x.column_name=c.col)) AS cols_ok \gset
\if :cols_ok
\else
 SELECT 1/0;
\endif
CREATE TEMP TABLE commands AS
SELECT format('CREATE INDEX IF NOT EXISTS %I ON %I.%I USING gist (shape);',table_name||'_shape_idx',:'target',table_name) AS sql,0 AS priority
FROM information_schema.columns WHERE table_schema=:'target' AND column_name='shape' AND udt_name='geometry'
UNION ALL
SELECT format('CREATE %sINDEX IF NOT EXISTS %I ON %I.%I (%s);',CASE WHEN p.is_unique THEN 'UNIQUE ' ELSE '' END,p.idx,:'target',p.tbl,(SELECT string_agg(format('%I',c),', ' ORDER BY ord) FROM unnest(p.cols) WITH ORDINALITY z(c,ord))),1
FROM index_plan p
WHERE NOT EXISTS (
 SELECT 1 FROM pg_index i JOIN pg_class t ON t.oid=i.indrelid JOIN pg_namespace n ON n.oid=t.relnamespace JOIN pg_class ix ON ix.oid=i.indexrelid JOIN pg_am am ON am.oid=ix.relam
 WHERE n.nspname=:'target' AND t.relname=p.tbl AND am.amname='btree' AND i.indisvalid AND i.indpred IS NULL AND i.indexprs IS NULL
 AND (NOT p.is_unique OR (i.indisunique AND i.indnkeyatts=cardinality(p.cols)))
 AND p.cols=ARRAY(SELECT a.attname::text FROM unnest(i.indkey) WITH ORDINALITY k(attnum,ord) JOIN pg_attribute a ON a.attrelid=t.oid AND a.attnum=k.attnum WHERE ord<=cardinality(p.cols) AND ord<=i.indnkeyatts ORDER BY ord)
)
AND NOT EXISTS (SELECT 1 FROM index_plan q WHERE q.tbl=p.tbl AND q.idx<>p.idx AND q.cols[1:cardinality(p.cols)]=p.cols AND (NOT p.is_unique OR (q.is_unique AND q.cols=p.cols)) AND (q.is_unique AND NOT p.is_unique OR cardinality(q.cols)>cardinality(p.cols) OR (q.cols=p.cols AND q.is_unique=p.is_unique AND q.idx<p.idx)));
SELECT sql FROM commands ORDER BY priority,sql;
\if :{?apply}
\else
 \set apply false
\endif
\if :apply
 SELECT sql FROM commands ORDER BY priority,sql \gexec
\else
 \echo 'Preview only. Set -v apply=true to execute.'
\endif
