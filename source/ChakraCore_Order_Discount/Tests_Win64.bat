@echo off
cd /d "%~dp0"
if not exist "bin\Win64\DiscountTests.exe" (
  echo First build DiscountTests.dproj or run Build_Win64.bat.
  pause
  exit /b 1
)
"bin\Win64\DiscountTests.exe" /no-pause
pause
