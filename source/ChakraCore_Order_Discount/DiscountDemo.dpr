program DiscountDemo;
{$APPTYPE GUI}
{$IFDEF FPC}{$mode delphiunicode}{$ENDIF}
uses Windows, SysUtils, Math,
  ChakraApi in 'src\ChakraApi.pas', LabSupport in 'src\LabSupport.pas',
  OrderCore in 'src\OrderCore.pas', OrderTests in 'src\OrderTests.pas',
  OrderWindow in 'src\OrderWindow.pas';
begin
  SetErrorMode(SEM_FAILCRITICALERRORS or SEM_NOGPFAULTERRORBOX);
  SetExceptionMask([exInvalidOp,exDenormalized,exZeroDivide,exOverflow,exUnderflow,exPrecision]);
  try RunOrderWindow;
  except on E:Exception do MessageBoxW(0,PWideChar(E.ClassName+': '+E.Message),'ChakraCore',MB_OK or MB_ICONERROR); end;
end.
