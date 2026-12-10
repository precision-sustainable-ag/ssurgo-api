# SSURGO annual update scripts

Copy this directory to `ssurgo-api/scripts/`. These are initial, reviewable automation scripts, based on the December 2026 migration and the actual saved 73-index / 78-relationship SQL outputs. They are not certified against a live USDA GeoPackage or Azure database. Do not run an unattended production update.

## Prerequisites

Windows OSGeo4W Shell; GDAL 3.7+ with PostgreSQL and GeoPackage drivers (use the current supported version); Python 3.9+ with stdlib sqlite3; PostgreSQL `psql` on PATH (for example, add the PostgreSQL client bin directory). No pip packages required. `import.bat` and `test.bat` delegate to Python for robust quoting, streaming key checks and JSON assertions. SQL scripts use **psql**, not SQLTools' SQL editor (`\gexec`, `\if`, `\ir` are psql commands).

Use the actual new release file and schemas; the following uses 2027 as an example. Create the empty target schema separately, as the import user or an authorized admin. Verify Azure server-wide free space and confirm the previous schema remains intact. Do not run while the target is serving production. Do not put credentials in Git. Use `%APPDATA%\postgresql\pgpass.conf` or `PGPASSFILE` with permissions restricted to your account; use `PGSSLMODE=verify-full` and `PGSSLROOTCERT` if your configured trust setup supports it. The examples use `require` as the existing connection baseline.

```cmd
set "PGHOST=dst-shared-postgres-psqlflexibleserver.postgres.database.azure.com"
set "PGPORT=5432"
set "PGUSER=ssurgo_admin"
set "PGDATABASE=ssurgo"
set "PGSSLMODE=require"
set "NEW=ssurgo2027"
set "OLD=ssurgo2026"
set "GPKG=C:\psa\ssurgo-api\SQLite_SSURGO_US\All_SSURGO_10_01_2027.gpkg"
```

```sql
CREATE SCHEMA ssurgo2027 AUTHORIZATION ssurgo_admin;
```

## Run in this order

From `scripts` in OSGeo4W Shell:

```cmd
import.bat "%GPKG%" %NEW% %OLD% --plan
import.bat "%GPKG%" %NEW% %OLD%
psql -X -w -v target=%NEW% -v previous=%OLD% -f types.sql
psql -X -w -v target=%NEW% -v previous=%OLD% -v apply=true -f types.sql
psql -X -w -v target=%NEW% -v previous=%OLD% -f indexes.sql
psql -X -w -v target=%NEW% -v previous=%OLD% -v apply=true -f indexes.sql
psql -X -w -v target=%NEW% -v previous=%OLD% -f validate.sql
```

Run commands **one at a time**. Stop on any nonzero exit status. Preview the type/index plans before adding `apply=true`. To retain output, redirect both streams to a log (`> validate-2027.log 2>&1`, for example). No script drops schemas or tables, uses `-overwrite`, changes the previous schema, or deploys code. Explicit target/previous variables guard against accidentally using the same schema, but cannot determine whether a selected target is serving live traffic: the operator must verify that.

### Import details

`--plan` inspects the source and prints the commands without connecting to or changing the destination. The actual import requires an existing, empty year-specific target schema, distinct from the previous release. All detected OGR layers are imported; an unexpected layer name, nonspatial FID layout, spatial layer set or source SRID stops the plan for review. It disables Arrow, preserves integer FID names and values, explodes `mupolygon`, and defers GiST indexes. Point layers declared MULTIPOINT are exploded to POINT; other spatial layer geometry types are explicitly assigned as in the runbook. Review if the actual release differs. Counts are checked for every table; for exploded layers the count is a lower bound, not an exact part-count check. A SHA-256 comparison of the complete ordered integer FID set for each nonspatial table and distinct non-null relationship key set for each spatial layer runs after each import. This is additional I/O but avoids the expensive FID repairs from 2026. It does not compare every non-key attribute or geometry. The completed `<target>-import-report.json` must be retained with the migration logs. Do not modify the source during import. A failed import leaves a partial target; inspect it, then arrange an explicitly authorized cleanup/recreate of the staging schema before retrying. There is deliberately no automatic resume or overwrite.

### Types and indexes

`types.sql` derives changes from the previous schema, retains key-suffixed and primary key fields as bigint, narrows only prior smallint/integer fields, and converts previously timestamp-valued sacatalog text fields using the 2026 format and UTC convention. Inspect date formats/ranges and decide whether large interpretation tables need rewriting. Remove unwanted planned changes by editing a reviewed copy; never apply blindly. If changing types after index creation, indexes may be rebuilt. `indexes.sql` reads current USDA metadata, flags differences from the 2026 metadata index names, skips spatial SI indexes in favor of GiST, and supplements API lookup indexes. It skips the known redundant nonunique sdvattribute index. Verify this omission still makes sense if USDA changes metadata. It attempts to avoid redundant B-tree prefixes; inspect existing invalid or same-name/different-definition indexes before applying. `IF NOT EXISTS` is not proof of index equivalence. All SQL is schema-qualified. Index/ALTER commands commit separately by default and can take substantial time and space.

### Validation

`validate.sql` runs the actual 78 relationship queries recovered from the 2026 migration, lists current relationship metadata for review, reports schema/count/geometry/survey differences, and runs ANALYZE. Compare current metadata with the baseline and add any new/changed relationship checks before approving a new release; the relationship list is not dynamically regenerated. The two 2026 featdesc exceptions are NOT automatically ignored: a nonzero orphan count fails validation, and any exception must be documented and verified against the source. Geometry validation checks registered types/SRID, not every coordinate or polygon validity. Verify missing API tables/columns and differences manually; count or schema changes are not automatically failures. The import JSON provides source key-set evidence, separate from SQL relationship checks.

## Test and deploy

Change the development branch `routes/pools.js` search_path to `options: '-c search_path=ssurgo2027,public',` and update release info in `public/routes.html`. Verify the API role has schema USAGE and SELECT access and that no query falls back to old tables in public. Deploy development using the existing pipeline. Then:

```cmd
test.bat https://developssurgo.covercrop-data.org/ https://ssurgo.covercrop-data.org/
```

The optional second URL compares default response field names/types and prints timings; identifiers and soil values may legitimately differ. The smoke tests use known 2026 examples and may need revised coordinates or keys in later releases. USDA service outages can cause failures unrelated to the local import. The tests do not establish full API coverage or prove the maximum component matches all unfiltered rows; review representative outputs manually, including ties and polygon structure. Add a verified Alaska location if available. Notify PSA, test downstream DSTs, promote the same tested build to production, then run `test.bat https://ssurgo.covercrop-data.org/`. Roll back by redeploying the previous build while retaining its schema. Cleanup is a separate approved operation; never drop public.

## Verification status

Python scripts syntax-checked in the authoring environment; Windows execution, GDAL import, PostgreSQL metadata SQL, and API integration require local/staging testing. The 2026 GeoPackage and live credentials were not available to the authoring environment. Run plan/preview first, then test using a disposable staging database/schema. No production credentials are included.
