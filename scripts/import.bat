@echo off
setlocal
if "%~3"=="" (
  echo Usage: import.bat "path\release.gpkg" ssurgo2027 ssurgo2026
  exit /b 2
)
if not defined PGHOST set "PGHOST=dst-shared-postgres-psqlflexibleserver.postgres.database.azure.com"
if not defined PGPORT set "PGPORT=5432"
if not defined PGUSER set "PGUSER=ssurgo_admin"
if not defined PGDATABASE set "PGDATABASE=ssurgo"
if not defined PGSSLMODE set "PGSSLMODE=require"
python "%~dp0import.py" "%~1" "%~2" "%~3" %4
exit /b %errorlevel%
