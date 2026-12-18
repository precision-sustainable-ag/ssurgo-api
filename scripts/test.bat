@echo off
setlocal
set "BASE=%~1"
if not defined BASE set "BASE=https://developssurgo.covercrop-data.org/"
python "%~dp0test.py" "%BASE%" "%~2"
exit /b %errorlevel%
