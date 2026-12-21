unit LabSupport;
{$IFDEF FPC}{$mode delphiunicode}{$ENDIF}

interface

uses Windows, SysUtils, Classes;

function LoadUtf8(const Path: UnicodeString): UnicodeString;
procedure SaveUtf8(const Path, Text: UnicodeString; Bom: Boolean = True);
procedure ConsoleLine(const Text: UnicodeString);
function Json(const Text: UnicodeString): UnicodeString;
function Html(const Text: UnicodeString): UnicodeString;
function EscapeLine(const Text: UnicodeString): UnicodeString;
function UnescapeLine(const Text: UnicodeString): UnicodeString;
function DecimalText(Value: Double): UnicodeString;
function FileSha256(const Path: UnicodeString): UnicodeString;
function FileVersion(const Path: UnicodeString): UnicodeString;
function WindowsDescription: UnicodeString;
function SystemDescription: UnicodeString;
function CompilerDescription: UnicodeString;

implementation

procedure BindProc(var Target; Address: Pointer);
begin Move(Address,Target,SizeOf(Address)); end;

function LoadUtf8(const Path: UnicodeString): UnicodeString;
var F: TFileStream; Bytes: UTF8String;
begin
  F := TFileStream.Create(Path, fmOpenRead or fmShareDenyWrite);
  try
    if F.Size > 16*1024*1024 then raise Exception.Create('Text file exceeds 16 MiB: '+Path);
    SetLength(Bytes, Integer(F.Size));
    if Length(Bytes)>0 then F.ReadBuffer(Bytes[1], Length(Bytes));
    Result := UTF8ToString(Bytes);
    if (Length(Result)>0) and (Result[1]=#$FEFF) then Delete(Result,1,1);
  finally F.Free; end;
end;

procedure SaveUtf8(const Path, Text: UnicodeString; Bom: Boolean);
var F: TFileStream; Bytes: UTF8String; Prefix: array[0..2] of Byte;
begin
  ForceDirectories(ExtractFileDir(Path));
  Bytes := UTF8Encode(Text);
  F := TFileStream.Create(Path,fmCreate);
  try
    if Bom then
    begin Prefix[0]:=$EF;Prefix[1]:=$BB;Prefix[2]:=$BF;F.WriteBuffer(Prefix,3);end;
    if Length(Bytes)>0 then F.WriteBuffer(Bytes[1],Length(Bytes));
  finally F.Free; end;
end;

procedure ConsoleLine(const Text: UnicodeString);
var H: THandle; Mode, Written: Cardinal; S: UnicodeString; Bytes: UTF8String;
begin
  H := GetStdHandle(STD_OUTPUT_HANDLE); S := Text+#13#10;
  if GetConsoleMode(H, Mode) then
    WriteConsoleW(H,PWideChar(S),Length(S),Written,nil)
  else begin Bytes:=UTF8Encode(S); if Length(Bytes)>0 then WriteFile(H,Bytes[1],Length(Bytes),Written,nil);end;
end;

function Json(const Text: UnicodeString): UnicodeString;
var I: Integer; C: WideChar;
begin
  Result := '"';
  for I:=1 to Length(Text) do
  begin
    C:=Text[I];
    case C of
      '"': Result:=Result+'\"';
      '\': Result:=Result+'\\';
      #8: Result:=Result+'\b';
      #9: Result:=Result+'\t';
      #10: Result:=Result+'\n';
      #13: Result:=Result+'\r';
    else
      if Ord(C)<32 then Result:=Result+'\u'+IntToHex(Ord(C),4)
      else Result:=Result+C;
    end;
  end;
  Result:=Result+'"';
end;

function Html(const Text: UnicodeString): UnicodeString;
begin
  Result:=StringReplace(Text,'&','&amp;',[rfReplaceAll]);
  Result:=StringReplace(Result,'<','&lt;',[rfReplaceAll]);
  Result:=StringReplace(Result,'>','&gt;',[rfReplaceAll]);
  Result:=StringReplace(Result,'"','&quot;',[rfReplaceAll]);
end;

function EscapeLine(const Text: UnicodeString): UnicodeString;
begin
  Result:=StringReplace(Text,'\','\\',[rfReplaceAll]);
  Result:=StringReplace(Result,#13,'\r',[rfReplaceAll]);
  Result:=StringReplace(Result,#10,'\n',[rfReplaceAll]);
end;

function UnescapeLine(const Text: UnicodeString): UnicodeString;
var I:Integer;
begin
  Result:='';I:=1;
  while I<=Length(Text) do
  begin
    if (Text[I]='\') and (I<Length(Text)) then
    begin
      Inc(I);
      case Text[I] of
        'n':Result:=Result+#10;
        'r':Result:=Result+#13;
      else Result:=Result+Text[I];end;
    end
    else Result:=Result+Text[I];
    Inc(I);
  end;
end;

function DecimalText(Value: Double): UnicodeString;
begin
  Result:=StringReplace(FormatFloat('0.000',Value),',','.',[rfReplaceAll]);
end;

type
  TCryptoHandle=NativeUInt;
  TAcquire=function(out Prov:TCryptoHandle;Container,Provider:PWideChar;ProviderType,Flags:Cardinal):BOOL;stdcall;
  TCreateHash=function(Prov:TCryptoHandle;Alg:Cardinal;Key:TCryptoHandle;Flags:Cardinal;out Hash:TCryptoHandle):BOOL;stdcall;
  THashData=function(Hash:TCryptoHandle;Data:Pointer;Size,Flags:Cardinal):BOOL;stdcall;
  TGetHash=function(Hash:TCryptoHandle;Param:Cardinal;Data:Pointer;var Size:Cardinal;Flags:Cardinal):BOOL;stdcall;
  TRelease=function(Prov:TCryptoHandle;Flags:Cardinal):BOOL;stdcall;
  TDestroyHash=function(Hash:TCryptoHandle):BOOL;stdcall;

function FileSha256(const Path: UnicodeString): UnicodeString;
var Module:HMODULE;Acquire:TAcquire;CreateHash:TCreateHash;HashData:THashData;GetHash:TGetHash;
  Release:TRelease;DestroyHash:TDestroyHash;Prov,Hash:TCryptoHandle;F:TFileStream;
  Buffer:array[0..65535] of Byte;Digest:array[0..31] of Byte;N,I:Integer;Size:Cardinal;
begin
  Result:='unavailable';Prov:=0;Hash:=0;F:=nil;
  Module:=LoadLibraryW('advapi32.dll');if Module=0 then Exit;
  try
    BindProc(Acquire, GetProcAddress(Module,'CryptAcquireContextW'));
    BindProc(CreateHash, GetProcAddress(Module,'CryptCreateHash'));
    BindProc(HashData, GetProcAddress(Module,'CryptHashData'));
    BindProc(GetHash, GetProcAddress(Module,'CryptGetHashParam'));
    BindProc(Release, GetProcAddress(Module,'CryptReleaseContext'));
    BindProc(DestroyHash, GetProcAddress(Module,'CryptDestroyHash'));
    if not (Assigned(Acquire) and Assigned(CreateHash) and Assigned(HashData) and
      Assigned(GetHash) and Assigned(Release) and Assigned(DestroyHash)) then Exit;
    if not Acquire(Prov,nil,nil,24,$F0000000) then Exit;
    if not CreateHash(Prov,$800C,0,0,Hash) then Exit;
    F:=TFileStream.Create(Path,fmOpenRead or fmShareDenyWrite);
    repeat
      N:=F.Read(Buffer,SizeOf(Buffer));
      if (N>0) and not HashData(Hash,@Buffer[0],N,0) then Exit;
    until N=0;
    Size:=32;if not GetHash(Hash,2,@Digest[0],Size,0) then Exit;
    Result:='';for I:=0 to 31 do Result:=Result+LowerCase(IntToHex(Digest[I],2));
  finally
    F.Free;
    if (Hash<>0) and Assigned(DestroyHash) then DestroyHash(Hash);
    if (Prov<>0) and Assigned(Release) then Release(Prov,0);
    FreeLibrary(Module);
  end;
end;

type
  TVersionBlock=record Signature,StructVersion,VersionMS,VersionLS:Cardinal;
    Rest:array[0..8] of Cardinal;end;
  PVersionBlock=^TVersionBlock;

function FileVersion(const Path: UnicodeString): UnicodeString;
var Size,Ignored,Len:Cardinal;Data:TBytes;Info:Pointer;V:PVersionBlock;
begin
  Result:='unknown';Ignored:=0;
  Size:=GetFileVersionInfoSizeW(PWideChar(Path),Ignored);if Size=0 then Exit;
  SetLength(Data,Size);
  if not GetFileVersionInfoW(PWideChar(Path),0,Size,@Data[0]) then Exit;
  if not VerQueryValueW(@Data[0],'\',Info,Len) then Exit;
  V:=PVersionBlock(Info);
  if (Len<16) or (V^.Signature<>$FEEF04BD) then Exit;
  Result:=IntToStr(V^.VersionMS shr 16)+'.'+IntToStr(V^.VersionMS and $FFFF)+'.'+
    IntToStr(V^.VersionLS shr 16)+'.'+IntToStr(V^.VersionLS and $FFFF);
end;

function WindowsDescription: UnicodeString;
var V:TOSVersionInfoW;
begin
  FillChar(V,SizeOf(V),0);V.dwOSVersionInfoSize:=SizeOf(V);
  if GetVersionExW(V) then
    Result:='Windows reported '+IntToStr(V.dwMajorVersion)+'.'+IntToStr(V.dwMinorVersion)+
      ' build '+IntToStr(V.dwBuildNumber)+' '+UnicodeString(PWideChar(@V.szCSDVersion[0]))
  else Result:='Windows version query failed';
end;

function SystemDescription: UnicodeString;
var Info:TSystemInfo;IsWow:BOOL;
  QueryWow:function(Process:THandle;out Wow:BOOL):BOOL;stdcall;
  NativeInfo:procedure(var Info:TSystemInfo);stdcall;
begin
  BindProc(NativeInfo, GetProcAddress(GetModuleHandleW('kernel32.dll'),'GetNativeSystemInfo'));
  if Assigned(NativeInfo) then NativeInfo(Info) else GetSystemInfo(Info);
  Result:='native_cpu_arch='+IntToStr(Info.wProcessorArchitecture)+
    '; logical_cpu_count='+IntToStr(Info.dwNumberOfProcessors)+
    '; pointer_bits='+IntToStr(SizeOf(Pointer)*8);
  BindProc(QueryWow, GetProcAddress(GetModuleHandleW('kernel32.dll'),'IsWow64Process'));
  IsWow:=False;
  if Assigned(QueryWow) and QueryWow(GetCurrentProcess,IsWow) then
    Result:=Result+'; wow64='+IntToStr(Ord(IsWow));
end;

function CompilerDescription: UnicodeString;
begin
  {$IFDEF FPC}Result:='Free Pascal compatibility build';
  {$ELSE}Result:='Delphi CompilerVersion '+DecimalText(CompilerVersion);{$ENDIF}
end;

end.
