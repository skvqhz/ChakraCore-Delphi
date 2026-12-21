@echo off
setlocal
cd /d "%~dp0"
if not exist "bin\Win32\ChakraLab.exe" (
  echo First build ChakraLab.dpr for Win32 in Delphi.
  echo See README_RU.md. Runtime DLLs are already included.
  pause
  exit /b 2
)
"bin\Win32\ChakraLab.exe" /no-pause %*
set "LAB_RESULT=%ERRORLEVEL%"
echo.
echo Exit code: %LAB_RESULT%
echo Reports are in the results folder.
pause
exit /b %LAB_RESULT%
