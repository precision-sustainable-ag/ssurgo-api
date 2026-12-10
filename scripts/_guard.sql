\set ON_ERROR_STOP on
\if :{?target}
\else
  \echo 'Missing -v target=ssurgoYYYY'
  SELECT 1/0;
\endif
\if :{?previous}
\else
  \echo 'Missing -v previous=ssurgoYYYY (or public for 2023)'
  SELECT 1/0;
\endif
SELECT current_database()='ssurgo'
   AND :'target' ~ '^ssurgo20[0-9]{2}$'
   AND (:'previous'='public' OR :'previous' ~ '^ssurgo20[0-9]{2}$')
   AND :'target'<>:'previous'
   AND (:'previous'='public' OR :'target'>:'previous')
   AND EXISTS (SELECT 1 FROM pg_namespace WHERE nspname=:'target')
   AND EXISTS (SELECT 1 FROM pg_namespace WHERE nspname=:'previous') AS safe \gset
\if :safe
\else
  \echo 'Unsafe database/schema selection; aborting.'
  SELECT 1/0;
\endif
SET search_path TO pg_catalog, public;
SET lock_timeout='30s';
\echo Target :target Previous :previous
