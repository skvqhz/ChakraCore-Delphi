@echo off
cd /d "%~dp0"
if not exist "bin\Win64\DiscountDemo.exe" (
  echo First build DiscountDemo.dproj for Win64 in Delphi XE5.
  pause
  exit /b 1
)
start "ChakraCore Discount" "bin\Win64\DiscountDemo.exe"
