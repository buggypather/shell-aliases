@echo off
rem (buggypather/shell-aliases) Puts aliases.doskey in your user folder and makes every new cmd window load it.
rem Safe to run again. It will not overwrite an AutoRun you already have.
setlocal
set "SRC=%~dp0aliases.doskey"
set "DEST=%USERPROFILE%\aliases.doskey"
if not exist "%SRC%" (echo aliases.doskey must be in the same folder as this file. & exit /b 1)
if exist "%DEST%" (
  copy /y "%DEST%" "%DEST%.bak" >nul
  echo Your old aliases.doskey was copied to aliases.doskey.bak
)
copy /y "%SRC%" "%DEST%" >nul
set "CUR="
for /f "skip=2 tokens=2,*" %%a in ('reg query "HKCU\Software\Microsoft\Command Processor" /v AutoRun 2^>nul') do set "CUR=%%b"
if defined CUR (
  echo %CUR% | find /i "aliases.doskey" >nul && (echo Already set up. Open a new cmd window. & exit /b 0)
  echo You already have an AutoRun command:
  echo   %CUR%
  echo Not changing it. To add the aliases, append this to it with " ^& " in between:
  echo   doskey /macrofile="%%USERPROFILE%%\aliases.doskey"
  exit /b 0
)
reg add "HKCU\Software\Microsoft\Command Processor" /v AutoRun /t REG_EXPAND_SZ /d "doskey /macrofile=\"%%USERPROFILE%%\aliases.doskey\"" /f >nul
if errorlevel 1 (echo Could not set AutoRun. & exit /b 1)
echo Done. Open a new cmd window and type: aliases
