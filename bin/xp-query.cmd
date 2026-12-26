@echo off
setlocal
set "ROOT=%~dp0.."
python "%ROOT%\bin\xp-query.py" %*
exit /b %ERRORLEVEL%