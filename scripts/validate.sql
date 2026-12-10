\ir _guard.sql
\echo 'Source FID key sets and row counts are checked by import.py; retain its completed JSON report.'
\echo 'Review annual metadata changes: the relationship tests below reproduce the 78 checks used in 2026.'
SELECT count(*) AS current_relationship_definitions FROM :"target".mdstatrshipmas;
SELECT * FROM :"target".mdstatrshipdet ORDER BY ltabphyname,rtabphyname,relationshipname;
CREATE TEMP TABLE relationship_results(relationship text,orphans bigint);
INSERT INTO relationship_results
SELECT 'chaashto -> chorizon' AS relationship, COUNT(*) AS orphans
FROM :"target".chaashto c
WHERE c.chkey IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".chorizon p
    WHERE p.chkey = c.chkey
);
INSERT INTO relationship_results
SELECT 'chconsistence -> chorizon' AS relationship, COUNT(*) AS orphans
FROM :"target".chconsistence c
WHERE c.chkey IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".chorizon p
    WHERE p.chkey = c.chkey
);
INSERT INTO relationship_results
SELECT 'chdesgnsuffix -> chorizon' AS relationship, COUNT(*) AS orphans
FROM :"target".chdesgnsuffix c
WHERE c.chkey IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".chorizon p
    WHERE p.chkey = c.chkey
);
INSERT INTO relationship_results
SELECT 'chfrags -> chorizon' AS relationship, COUNT(*) AS orphans
FROM :"target".chfrags c
WHERE c.chkey IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".chorizon p
    WHERE p.chkey = c.chkey
);
INSERT INTO relationship_results
SELECT 'chorizon -> component' AS relationship, COUNT(*) AS orphans
FROM :"target".chorizon c
WHERE c.cokey IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".component p
    WHERE p.cokey = c.cokey
);
INSERT INTO relationship_results
SELECT 'chpores -> chorizon' AS relationship, COUNT(*) AS orphans
FROM :"target".chpores c
WHERE c.chkey IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".chorizon p
    WHERE p.chkey = c.chkey
);
INSERT INTO relationship_results
SELECT 'chstruct -> chstructgrp' AS relationship, COUNT(*) AS orphans
FROM :"target".chstruct c
WHERE c.chstructgrpkey IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".chstructgrp p
    WHERE p.chstructgrpkey = c.chstructgrpkey
);
INSERT INTO relationship_results
SELECT 'chstructgrp -> chorizon' AS relationship, COUNT(*) AS orphans
FROM :"target".chstructgrp c
WHERE c.chkey IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".chorizon p
    WHERE p.chkey = c.chkey
);
INSERT INTO relationship_results
SELECT 'chtext -> chorizon' AS relationship, COUNT(*) AS orphans
FROM :"target".chtext c
WHERE c.chkey IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".chorizon p
    WHERE p.chkey = c.chkey
);
INSERT INTO relationship_results
SELECT 'chtexture -> chtexturegrp' AS relationship, COUNT(*) AS orphans
FROM :"target".chtexture c
WHERE c.chtgkey IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".chtexturegrp p
    WHERE p.chtgkey = c.chtgkey
);
INSERT INTO relationship_results
SELECT 'chtexturegrp -> chorizon' AS relationship, COUNT(*) AS orphans
FROM :"target".chtexturegrp c
WHERE c.chkey IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".chorizon p
    WHERE p.chkey = c.chkey
);
INSERT INTO relationship_results
SELECT 'chtexturemod -> chtexture' AS relationship, COUNT(*) AS orphans
FROM :"target".chtexturemod c
WHERE c.chtkey IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".chtexture p
    WHERE p.chtkey = c.chtkey
);
INSERT INTO relationship_results
SELECT 'chunified -> chorizon' AS relationship, COUNT(*) AS orphans
FROM :"target".chunified c
WHERE c.chkey IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".chorizon p
    WHERE p.chkey = c.chkey
);
INSERT INTO relationship_results
SELECT 'cocanopycover -> component' AS relationship, COUNT(*) AS orphans
FROM :"target".cocanopycover c
WHERE c.cokey IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".component p
    WHERE p.cokey = c.cokey
);
INSERT INTO relationship_results
SELECT 'cocropyld -> component' AS relationship, COUNT(*) AS orphans
FROM :"target".cocropyld c
WHERE c.cokey IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".component p
    WHERE p.cokey = c.cokey
);
INSERT INTO relationship_results
SELECT 'codiagfeatures -> component' AS relationship, COUNT(*) AS orphans
FROM :"target".codiagfeatures c
WHERE c.cokey IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".component p
    WHERE p.cokey = c.cokey
);
INSERT INTO relationship_results
SELECT 'coecoclass -> component' AS relationship, COUNT(*) AS orphans
FROM :"target".coecoclass c
WHERE c.cokey IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".component p
    WHERE p.cokey = c.cokey
);
INSERT INTO relationship_results
SELECT 'coeplants -> component' AS relationship, COUNT(*) AS orphans
FROM :"target".coeplants c
WHERE c.cokey IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".component p
    WHERE p.cokey = c.cokey
);
INSERT INTO relationship_results
SELECT 'coerosionacc -> component' AS relationship, COUNT(*) AS orphans
FROM :"target".coerosionacc c
WHERE c.cokey IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".component p
    WHERE p.cokey = c.cokey
);
INSERT INTO relationship_results
SELECT 'coforprod -> component' AS relationship, COUNT(*) AS orphans
FROM :"target".coforprod c
WHERE c.cokey IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".component p
    WHERE p.cokey = c.cokey
);
INSERT INTO relationship_results
SELECT 'coforprodo -> coforprod' AS relationship, COUNT(*) AS orphans
FROM :"target".coforprodo c
WHERE c.cofprodkey IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".coforprod p
    WHERE p.cofprodkey = c.cofprodkey
);
INSERT INTO relationship_results
SELECT 'cogeomordesc -> component' AS relationship, COUNT(*) AS orphans
FROM :"target".cogeomordesc c
WHERE c.cokey IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".component p
    WHERE p.cokey = c.cokey
);
INSERT INTO relationship_results
SELECT 'cohydriccriteria -> component' AS relationship, COUNT(*) AS orphans
FROM :"target".cohydriccriteria c
WHERE c.cokey IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".component p
    WHERE p.cokey = c.cokey
);
INSERT INTO relationship_results
SELECT 'cointerp -> component' AS relationship, COUNT(*) AS orphans
FROM :"target".cointerp c
WHERE c.cokey IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".component p
    WHERE p.cokey = c.cokey
);
INSERT INTO relationship_results
SELECT 'comonth -> component' AS relationship, COUNT(*) AS orphans
FROM :"target".comonth c
WHERE c.cokey IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".component p
    WHERE p.cokey = c.cokey
);
INSERT INTO relationship_results
SELECT 'component -> mapunit' AS relationship, COUNT(*) AS orphans
FROM :"target".component c
WHERE c.mukey IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".mapunit p
    WHERE p.mukey = c.mukey
);
INSERT INTO relationship_results
SELECT 'copm -> copmgrp' AS relationship, COUNT(*) AS orphans
FROM :"target".copm c
WHERE c.copmgrpkey IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".copmgrp p
    WHERE p.copmgrpkey = c.copmgrpkey
);
INSERT INTO relationship_results
SELECT 'copmgrp -> component' AS relationship, COUNT(*) AS orphans
FROM :"target".copmgrp c
WHERE c.cokey IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".component p
    WHERE p.cokey = c.cokey
);
INSERT INTO relationship_results
SELECT 'copwindbreak -> component' AS relationship, COUNT(*) AS orphans
FROM :"target".copwindbreak c
WHERE c.cokey IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".component p
    WHERE p.cokey = c.cokey
);
INSERT INTO relationship_results
SELECT 'corestrictions -> component' AS relationship, COUNT(*) AS orphans
FROM :"target".corestrictions c
WHERE c.cokey IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".component p
    WHERE p.cokey = c.cokey
);
INSERT INTO relationship_results
SELECT 'cosoilmoist -> comonth' AS relationship, COUNT(*) AS orphans
FROM :"target".cosoilmoist c
WHERE c.comonthkey IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".comonth p
    WHERE p.comonthkey = c.comonthkey
);
INSERT INTO relationship_results
SELECT 'cosoiltemp -> comonth' AS relationship, COUNT(*) AS orphans
FROM :"target".cosoiltemp c
WHERE c.comonthkey IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".comonth p
    WHERE p.comonthkey = c.comonthkey
);
INSERT INTO relationship_results
SELECT 'cosurffrags -> component' AS relationship, COUNT(*) AS orphans
FROM :"target".cosurffrags c
WHERE c.cokey IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".component p
    WHERE p.cokey = c.cokey
);
INSERT INTO relationship_results
SELECT 'cosurfmorphgc -> cogeomordesc' AS relationship, COUNT(*) AS orphans
FROM :"target".cosurfmorphgc c
WHERE c.cogeomdkey IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".cogeomordesc p
    WHERE p.cogeomdkey = c.cogeomdkey
);
INSERT INTO relationship_results
SELECT 'cosurfmorphhpp -> cogeomordesc' AS relationship, COUNT(*) AS orphans
FROM :"target".cosurfmorphhpp c
WHERE c.cogeomdkey IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".cogeomordesc p
    WHERE p.cogeomdkey = c.cogeomdkey
);
INSERT INTO relationship_results
SELECT 'cosurfmorphmr -> cogeomordesc' AS relationship, COUNT(*) AS orphans
FROM :"target".cosurfmorphmr c
WHERE c.cogeomdkey IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".cogeomordesc p
    WHERE p.cogeomdkey = c.cogeomdkey
);
INSERT INTO relationship_results
SELECT 'cosurfmorphss -> cogeomordesc' AS relationship, COUNT(*) AS orphans
FROM :"target".cosurfmorphss c
WHERE c.cogeomdkey IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".cogeomordesc p
    WHERE p.cogeomdkey = c.cogeomdkey
);
INSERT INTO relationship_results
SELECT 'cotaxfmmin -> component' AS relationship, COUNT(*) AS orphans
FROM :"target".cotaxfmmin c
WHERE c.cokey IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".component p
    WHERE p.cokey = c.cokey
);
INSERT INTO relationship_results
SELECT 'cotaxmoistcl -> component' AS relationship, COUNT(*) AS orphans
FROM :"target".cotaxmoistcl c
WHERE c.cokey IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".component p
    WHERE p.cokey = c.cokey
);
INSERT INTO relationship_results
SELECT 'cotext -> component' AS relationship, COUNT(*) AS orphans
FROM :"target".cotext c
WHERE c.cokey IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".component p
    WHERE p.cokey = c.cokey
);
INSERT INTO relationship_results
SELECT 'cotreestomng -> component' AS relationship, COUNT(*) AS orphans
FROM :"target".cotreestomng c
WHERE c.cokey IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".component p
    WHERE p.cokey = c.cokey
);
INSERT INTO relationship_results
SELECT 'cotxfmother -> component' AS relationship, COUNT(*) AS orphans
FROM :"target".cotxfmother c
WHERE c.cokey IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".component p
    WHERE p.cokey = c.cokey
);
INSERT INTO relationship_results
SELECT 'distinterpmd -> distmd' AS relationship, COUNT(*) AS orphans
FROM :"target".distinterpmd c
WHERE c.distmdkey IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".distmd p
    WHERE p.distmdkey = c.distmdkey
);
INSERT INTO relationship_results
SELECT 'distlegendmd -> distmd' AS relationship, COUNT(*) AS orphans
FROM :"target".distlegendmd c
WHERE c.distmdkey IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".distmd p
    WHERE p.distmdkey = c.distmdkey
);
INSERT INTO relationship_results
SELECT 'featdesc -> sacatalog' AS relationship, COUNT(*) AS orphans
FROM :"target".featdesc c
WHERE c.areasymbol IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".sacatalog p
    WHERE p.areasymbol = c.areasymbol
);
INSERT INTO relationship_results
SELECT 'featline -> featdesc' AS relationship, COUNT(*) AS orphans
FROM :"target".featline c
WHERE c.featkey IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".featdesc p
    WHERE p.featkey = c.featkey
);
INSERT INTO relationship_results
SELECT 'featline -> sacatalog' AS relationship, COUNT(*) AS orphans
FROM :"target".featline c
WHERE c.areasymbol IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".sacatalog p
    WHERE p.areasymbol = c.areasymbol
);
INSERT INTO relationship_results
SELECT 'featpoint -> featdesc' AS relationship, COUNT(*) AS orphans
FROM :"target".featpoint c
WHERE c.featkey IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".featdesc p
    WHERE p.featkey = c.featkey
);
INSERT INTO relationship_results
SELECT 'featpoint -> sacatalog' AS relationship, COUNT(*) AS orphans
FROM :"target".featpoint c
WHERE c.areasymbol IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".sacatalog p
    WHERE p.areasymbol = c.areasymbol
);
INSERT INTO relationship_results
SELECT 'laoverlap -> legend' AS relationship, COUNT(*) AS orphans
FROM :"target".laoverlap c
WHERE c.lkey IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".legend p
    WHERE p.lkey = c.lkey
);
INSERT INTO relationship_results
SELECT 'legend -> sacatalog' AS relationship, COUNT(*) AS orphans
FROM :"target".legend c
WHERE c.areasymbol IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".sacatalog p
    WHERE p.areasymbol = c.areasymbol
);
INSERT INTO relationship_results
SELECT 'legendtext -> legend' AS relationship, COUNT(*) AS orphans
FROM :"target".legendtext c
WHERE c.lkey IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".legend p
    WHERE p.lkey = c.lkey
);
INSERT INTO relationship_results
SELECT 'mapunit -> legend' AS relationship, COUNT(*) AS orphans
FROM :"target".mapunit c
WHERE c.lkey IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".legend p
    WHERE p.lkey = c.lkey
);
INSERT INTO relationship_results
SELECT 'mdstatdomdet -> mdstatdommas' AS relationship, COUNT(*) AS orphans
FROM :"target".mdstatdomdet c
WHERE c.domainname IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".mdstatdommas p
    WHERE p.domainname = c.domainname
);
INSERT INTO relationship_results
SELECT 'mdstatidxdet -> mdstatidxmas' AS relationship, COUNT(*) AS orphans
FROM :"target".mdstatidxdet c
WHERE c.idxphyname IS NOT NULL AND c.tabphyname IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".mdstatidxmas p
    WHERE p.idxphyname = c.idxphyname AND p.tabphyname = c.tabphyname
);
INSERT INTO relationship_results
SELECT 'mdstatidxmas -> mdstattabs' AS relationship, COUNT(*) AS orphans
FROM :"target".mdstatidxmas c
WHERE c.tabphyname IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".mdstattabs p
    WHERE p.tabphyname = c.tabphyname
);
INSERT INTO relationship_results
SELECT 'mdstatrshipdet -> mdstatrshipmas' AS relationship, COUNT(*) AS orphans
FROM :"target".mdstatrshipdet c
WHERE c.ltabphyname IS NOT NULL AND c.relationshipname IS NOT NULL AND c.rtabphyname IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".mdstatrshipmas p
    WHERE p.ltabphyname = c.ltabphyname AND p.relationshipname = c.relationshipname AND p.rtabphyname = c.rtabphyname
);
INSERT INTO relationship_results
SELECT 'mdstatrshipmas -> mdstattabs' AS relationship, COUNT(*) AS orphans
FROM :"target".mdstatrshipmas c
WHERE c.ltabphyname IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".mdstattabs p
    WHERE p.tabphyname = c.ltabphyname
);
INSERT INTO relationship_results
SELECT 'mdstatrshipmas -> mdstattabs' AS relationship, COUNT(*) AS orphans
FROM :"target".mdstatrshipmas c
WHERE c.rtabphyname IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".mdstattabs p
    WHERE p.tabphyname = c.rtabphyname
);
INSERT INTO relationship_results
SELECT 'mdstattabcols -> mdstatdommas' AS relationship, COUNT(*) AS orphans
FROM :"target".mdstattabcols c
WHERE c.domainname IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".mdstatdommas p
    WHERE p.domainname = c.domainname
);
INSERT INTO relationship_results
SELECT 'mdstattabcols -> mdstattabs' AS relationship, COUNT(*) AS orphans
FROM :"target".mdstattabcols c
WHERE c.tabphyname IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".mdstattabs p
    WHERE p.tabphyname = c.tabphyname
);
INSERT INTO relationship_results
SELECT 'muaggatt -> mapunit' AS relationship, COUNT(*) AS orphans
FROM :"target".muaggatt c
WHERE c.mukey IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".mapunit p
    WHERE p.mukey = c.mukey
);
INSERT INTO relationship_results
SELECT 'muaoverlap -> laoverlap' AS relationship, COUNT(*) AS orphans
FROM :"target".muaoverlap c
WHERE c.lareaovkey IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".laoverlap p
    WHERE p.lareaovkey = c.lareaovkey
);
INSERT INTO relationship_results
SELECT 'muaoverlap -> mapunit' AS relationship, COUNT(*) AS orphans
FROM :"target".muaoverlap c
WHERE c.mukey IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".mapunit p
    WHERE p.mukey = c.mukey
);
INSERT INTO relationship_results
SELECT 'mucropyld -> mapunit' AS relationship, COUNT(*) AS orphans
FROM :"target".mucropyld c
WHERE c.mukey IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".mapunit p
    WHERE p.mukey = c.mukey
);
INSERT INTO relationship_results
SELECT 'muline -> mapunit' AS relationship, COUNT(*) AS orphans
FROM :"target".muline c
WHERE c.mukey IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".mapunit p
    WHERE p.mukey = c.mukey
);
INSERT INTO relationship_results
SELECT 'muline -> sacatalog' AS relationship, COUNT(*) AS orphans
FROM :"target".muline c
WHERE c.areasymbol IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".sacatalog p
    WHERE p.areasymbol = c.areasymbol
);
INSERT INTO relationship_results
SELECT 'mupoint -> mapunit' AS relationship, COUNT(*) AS orphans
FROM :"target".mupoint c
WHERE c.mukey IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".mapunit p
    WHERE p.mukey = c.mukey
);
INSERT INTO relationship_results
SELECT 'mupoint -> sacatalog' AS relationship, COUNT(*) AS orphans
FROM :"target".mupoint c
WHERE c.areasymbol IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".sacatalog p
    WHERE p.areasymbol = c.areasymbol
);
INSERT INTO relationship_results
SELECT 'mupolygon -> mapunit' AS relationship, COUNT(*) AS orphans
FROM :"target".mupolygon c
WHERE c.mukey IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".mapunit p
    WHERE p.mukey = c.mukey
);
INSERT INTO relationship_results
SELECT 'mupolygon -> sacatalog' AS relationship, COUNT(*) AS orphans
FROM :"target".mupolygon c
WHERE c.areasymbol IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".sacatalog p
    WHERE p.areasymbol = c.areasymbol
);
INSERT INTO relationship_results
SELECT 'mutext -> mapunit' AS relationship, COUNT(*) AS orphans
FROM :"target".mutext c
WHERE c.mukey IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".mapunit p
    WHERE p.mukey = c.mukey
);
INSERT INTO relationship_results
SELECT 'sacatalogmbr -> sacatalog' AS relationship, COUNT(*) AS orphans
FROM :"target".sacatalogmbr c
WHERE c.areasymbol IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".sacatalog p
    WHERE p.areasymbol = c.areasymbol
);
INSERT INTO relationship_results
SELECT 'sainterp -> sacatalog' AS relationship, COUNT(*) AS orphans
FROM :"target".sainterp c
WHERE c.areasymbol IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".sacatalog p
    WHERE p.areasymbol = c.areasymbol
);
INSERT INTO relationship_results
SELECT 'sapolygon -> legend' AS relationship, COUNT(*) AS orphans
FROM :"target".sapolygon c
WHERE c.lkey IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".legend p
    WHERE p.lkey = c.lkey
);
INSERT INTO relationship_results
SELECT 'sapolygon -> sacatalog' AS relationship, COUNT(*) AS orphans
FROM :"target".sapolygon c
WHERE c.areasymbol IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".sacatalog p
    WHERE p.areasymbol = c.areasymbol
);
INSERT INTO relationship_results
SELECT 'sdvattribute -> sdvfolderattribute' AS relationship, COUNT(*) AS orphans
FROM :"target".sdvattribute c
WHERE c.attributekey IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".sdvfolderattribute p
    WHERE p.attributekey = c.attributekey
);
INSERT INTO relationship_results
SELECT 'sdvfolderattribute -> sdvfolder' AS relationship, COUNT(*) AS orphans
FROM :"target".sdvfolderattribute c
WHERE c.folderkey IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM :"target".sdvfolder p
    WHERE p.folderkey = c.folderkey
);
SELECT * FROM relationship_results ORDER BY orphans DESC,relationship;
SELECT count(*) AS checks,count(*) FILTER (WHERE orphans=0) AS passed,count(*) FILTER (WHERE orphans>0) AS review FROM relationship_results;
SELECT 'previous' AS release,(SELECT count(*) FROM :"previous".mapunit) AS mapunits,(SELECT count(*) FROM :"previous".mupolygon) AS polygons,(SELECT count(*) FROM :"previous".sacatalog) AS surveys
UNION ALL SELECT 'target',(SELECT count(*) FROM :"target".mapunit),(SELECT count(*) FROM :"target".mupolygon),(SELECT count(*) FROM :"target".sacatalog);
SELECT f_table_name,f_geometry_column,type,srid FROM public.geometry_columns WHERE f_table_schema=:'target' ORDER BY f_table_name;
SELECT count(*)=6 AND coalesce(bool_and(srid=4326 AND f_geometry_column='shape' AND type=CASE f_table_name WHEN 'mupolygon' THEN 'MULTIPOLYGON' WHEN 'sapolygon' THEN 'MULTIPOLYGON' WHEN 'muline' THEN 'MULTILINESTRING' WHEN 'featline' THEN 'MULTILINESTRING' WHEN 'mupoint' THEN 'POINT' WHEN 'featpoint' THEN 'POINT' END),false) AS geometry_ok FROM public.geometry_columns WHERE f_table_schema=:'target' \gset
SELECT 'removed' AS change,o.areasymbol,o.areaname FROM :"previous".sacatalog o WHERE NOT EXISTS(SELECT 1 FROM :"target".sacatalog n WHERE n.areasymbol=o.areasymbol)
UNION ALL SELECT 'added',n.areasymbol,n.areaname FROM :"target".sacatalog n WHERE NOT EXISTS(SELECT 1 FROM :"previous".sacatalog o WHERE o.areasymbol=n.areasymbol) ORDER BY 1,2;
SELECT count(*) AS surveys,min(saverest) AS earliest,max(saverest) AS latest FROM :"target".sacatalog;
SELECT m.mukey,m.muname FROM :"target".mapunit m WHERE NOT EXISTS(SELECT 1 FROM :"target".mupolygon p WHERE p.mukey=m.mukey);
SELECT o.table_name,o.column_name,o.data_type AS previous_type,n.data_type AS target_type FROM information_schema.columns o LEFT JOIN information_schema.columns n ON n.table_schema=:'target' AND n.table_name=o.table_name AND n.column_name=o.column_name WHERE o.table_schema=:'previous' AND (n.column_name IS NULL OR n.data_type<>o.data_type) ORDER BY o.table_name,o.column_name;
SELECT n.table_name,n.column_name,n.data_type AS added_type FROM information_schema.columns n WHERE n.table_schema=:'target' AND NOT EXISTS(SELECT 1 FROM information_schema.columns o WHERE o.table_schema=:'previous' AND o.table_name=n.table_name AND o.column_name=n.column_name) ORDER BY n.table_name,n.column_name;
SELECT format('ANALYZE %I.%I;',schemaname,tablename) FROM pg_tables WHERE schemaname=:'target' ORDER BY tablename \gexec
\if :geometry_ok
\else
 \echo 'Unexpected geometry definitions. Investigate before deployment.'
 SELECT 1/0;
\endif
-- No automatic exception for featdesc: annual source must be checked.
SELECT NOT EXISTS(SELECT 1 FROM relationship_results WHERE orphans>0) AS rel_ok \gset
\if :rel_ok
 \echo 'All baseline relationship checks passed. Review metadata and other results manually.'
\else
 \echo 'Relationship exceptions found; compare with source and document before deployment.'
 SELECT 1/0;
\endif
