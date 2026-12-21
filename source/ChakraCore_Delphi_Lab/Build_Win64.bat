@echo off
setlocal
cd /d "%~dp0"
set "LAB_DCC=dcc64.exe"
where dcc64.exe >nul 2>nul
if errorlevel 1 (
  if defined BDS if exist "%BDS%\bin\dcc64.exe" set "LAB_DCC=%BDS%\bin\dcc64.exe"
)
if not exist "bin\Win64" mkdir "bin\Win64"
if not exist "build\Win64" mkdir "build\Win64"
"%LAB_DCC%" -B -Q -NSSystem;Winapi -U"src" -E"bin\Win64" -N0"build\Win64" ChakraLab.dpr
if errorlevel 1 (
  echo Build failed. Open ChakraLab.dpr in Delphi and select Win64.
  echo Or run this file from the RAD Studio Command Prompt.
  exit /b 1
)
echo Built bin\Win64\ChakraLab.exe
exit /b 0
