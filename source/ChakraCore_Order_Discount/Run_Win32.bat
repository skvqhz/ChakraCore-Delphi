@echo off
cd /d "%~dp0"
if not exist "bin\Win32\DiscountDemo.exe" (
  echo First build DiscountDemo.dproj for Win32 in Delphi XE5.
  pause
  exit /b 1
)
start "ChakraCore Discount" "bin\Win32\DiscountDemo.exe"
