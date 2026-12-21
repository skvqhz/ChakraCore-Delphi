@echo off
cd /d "%~dp0"
if not exist "bin\Win32\DiscountTests.exe" (
  echo First build DiscountTests.dproj or run Build_Win32.bat.
  pause
  exit /b 1
)
"bin\Win32\DiscountTests.exe" /no-pause
pause
