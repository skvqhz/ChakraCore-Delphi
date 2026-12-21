program ChakraLab;
{$APPTYPE CONSOLE}
{$IFDEF FPC}{$mode delphiunicode}{$ENDIF}

uses
  Windows, SysUtils, Math,
  LabSupport in 'src\LabSupport.pas',
  ChakraApi in 'src\ChakraApi.pas',
  LabRunner in 'src\LabRunner.pas';

begin
  SetErrorMode(SEM_FAILCRITICALERRORS or SEM_NOGPFAULTERRORBOX);
  SetExceptionMask([exInvalidOp,exDenormalized,exZeroDivide,exOverflow,exUnderflow,exPrecision]);
  try
    RunLab;
  except
    on E:Exception do
    begin
      ConsoleLine(E.ClassName+': '+E.Message);
      ExitCode:=2;
    end;
  end;
end.
