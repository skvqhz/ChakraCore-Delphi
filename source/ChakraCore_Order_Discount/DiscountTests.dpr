program DiscountTests;
{$APPTYPE CONSOLE}
{$IFDEF FPC}{$mode delphiunicode}{$ENDIF}
uses Windows, SysUtils, Classes, Math,
  ChakraApi in 'src\ChakraApi.pas', LabSupport in 'src\LabSupport.pas',
  OrderCore in 'src\OrderCore.pas', OrderTests in 'src\OrderTests.pas';
var Lines:TStringList; Folder:UnicodeString; I:Integer; NoPause:Boolean;
begin
  SetErrorMode(SEM_FAILCRITICALERRORS or SEM_NOGPFAULTERRORBOX);
  SetExceptionMask([exInvalidOp,exDenormalized,exZeroDivide,exOverflow,exUnderflow,exPrecision]);
  NoPause:=False; for I:=1 to ParamCount do if SameText(ParamStr(I),'/no-pause') then NoPause:=True;
  Lines:=TStringList.Create;
  try
    try
      if not RunSuite(FindRoot,Lines,Folder) then ExitCode:=1;
      for I:=0 to Lines.Count-1 do ConsoleLine(Lines[I]);
    except on E:Exception do begin ConsoleLine(E.ClassName+': '+E.Message); ExitCode:=2; end; end;
  finally Lines.Free; end;
  if not NoPause then begin ConsoleLine('Нажмите Enter для выхода...'); Readln; end;
end.
