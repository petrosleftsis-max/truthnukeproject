@echo off
setlocal DisableDelayedExpansion
if not "%~2"=="" (
  echo Drop one folder containing the entire batch, or double-click to back up all project art.
  pause
  exit /b 1
)
if "%~1"=="" (
  py -3 -I -B "%~dp0tools\save_artist_work.py"
) else (
  py -3 -I -B "%~dp0tools\save_artist_work.py" "%~f1"
)
set "result=%errorlevel%"
if not "%result%"=="0" echo Backup incomplete. Keep the originals and check the error above.
pause
exit /b %result%
