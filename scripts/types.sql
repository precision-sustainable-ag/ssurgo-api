\ir _guard.sql
\echo 'Restoring previous integer types (except identifiers); review generated SQL first.'
CREATE TEMP TABLE type_plan AS
SELECT format('ALTER TABLE %I.%I %s;', :'target', o.table_name,
  string_agg(format('ALTER COLUMN %I TYPE %s',o.column_name,o.data_type),', ' ORDER BY o.ordinal_position)) AS sql
FROM information_schema.columns o
JOIN information_schema.columns n USING(table_name,column_name)
WHERE o.table_schema=:'previous' AND n.table_schema=:'target'
  AND o.data_type IN ('integer','smallint') AND n.data_type='bigint'
  AND o.column_name<>'objectid' AND o.column_name !~ 'key$'
  AND NOT EXISTS (SELECT 1 FROM information_schema.table_constraints tc JOIN information_schema.key_column_usage k USING(constraint_catalog,constraint_schema,constraint_name,table_catalog,table_schema,table_name) WHERE tc.constraint_type='PRIMARY KEY' AND k.table_schema=n.table_schema AND k.table_name=n.table_name AND k.column_name=n.column_name)
GROUP BY o.table_name ORDER BY o.table_name;
SET TIME ZONE 'UTC';
INSERT INTO type_plan
SELECT format('ALTER TABLE %I.sacatalog %s;', :'target',
 string_agg(format($fmt$ALTER COLUMN %I TYPE timestamp without time zone USING to_timestamp(NULLIF(btrim(%I), ''), 'MM/DD/YYYY HH24:MI:SS')::timestamp without time zone$fmt$,n.column_name,n.column_name),', ' ORDER BY n.ordinal_position))
FROM information_schema.columns n JOIN information_schema.columns o USING(table_name,column_name)
WHERE n.table_schema=:'target' AND o.table_schema=:'previous' AND n.table_name='sacatalog'
 AND n.data_type IN ('text','character varying') AND o.data_type LIKE 'timestamp%'
HAVING count(*)>0;
TABLE type_plan;
\if :{?apply}
\else
  \set apply false
\endif
\if :apply
 SELECT sql FROM type_plan \gexec
\else
 \echo 'Preview only. Set -v apply=true to execute after reviewing.'
\endif
