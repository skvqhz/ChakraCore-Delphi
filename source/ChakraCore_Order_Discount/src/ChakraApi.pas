unit ChakraApi;

{$IFDEF FPC}{$mode delphiunicode}{$ENDIF}

interface

uses Windows, SysUtils, Classes;

type
  JsValueRef = Pointer;
  JsRuntimeHandle = Pointer;
  JsContextRef = Pointer;
  JsPropertyIdRef = Pointer;
  PJsValueRef = ^JsValueRef;
  TJsArguments = array[0..65534] of JsValueRef;
  PJsArguments = ^TJsArguments;
  TPromiseCallback = procedure(Task: JsValueRef; State: Pointer); stdcall;
  TNativeCallback = function(Callee: JsValueRef; IsConstructCall: Boolean;
    Arguments: PJsArguments; ArgumentCount: Word; State: Pointer): JsValueRef; stdcall;

  TJsApi = class
  private
    FModule: HMODULE;
    function Required(const Name: AnsiString): Pointer;
  public
    JsCreateRuntime: function(Attributes: Cardinal; ThreadService: Pointer;
      out Runtime: JsRuntimeHandle): Integer; stdcall;
    JsCreateContext: function(Runtime: JsRuntimeHandle; out Context: JsContextRef): Integer; stdcall;
    JsSetCurrentContext: function(Context: JsContextRef): Integer; stdcall;
    JsDisposeRuntime: function(Runtime: JsRuntimeHandle): Integer; stdcall;
    JsSetRuntimeMemoryLimit: function(Runtime: JsRuntimeHandle; Limit: NativeUInt): Integer; stdcall;
    JsCollectGarbage: function(Runtime: JsRuntimeHandle): Integer; stdcall;
    JsRunScript: function(Script: PWideChar; SourceContext: NativeUInt;
      SourceUrl: PWideChar; out Value: JsValueRef): Integer; stdcall;
    JsConvertValueToString: function(Value: JsValueRef; out TextValue: JsValueRef): Integer; stdcall;
    JsStringToPointer: function(Value: JsValueRef; out Data: PWideChar; out Length: NativeUInt): Integer; stdcall;
    JsPointerToString: function(Data: PWideChar; Length: NativeUInt; out Value: JsValueRef): Integer; stdcall;
    JsGetAndClearException: function(out Value: JsValueRef): Integer; stdcall;
    JsGetAndClearExceptionWithMetadata: function(out Value: JsValueRef): Integer; stdcall;
    JsGetPropertyIdFromName: function(Name: PWideChar; out Id: JsPropertyIdRef): Integer; stdcall;
    JsGetProperty: function(Obj: JsValueRef; Id: JsPropertyIdRef; out Value: JsValueRef): Integer; stdcall;
    JsSetProperty: function(Obj: JsValueRef; Id: JsPropertyIdRef; Value: JsValueRef; Strict: Boolean): Integer; stdcall;
    JsGetGlobalObject: function(out Value: JsValueRef): Integer; stdcall;
    JsGetUndefinedValue: function(out Value: JsValueRef): Integer; stdcall;
    JsCallFunction: function(Func: JsValueRef; Arguments: PJsValueRef;
      Count: Word; out Value: JsValueRef): Integer; stdcall;
    JsAddRef: function(Value: Pointer; out Count: Cardinal): Integer; stdcall;
    JsRelease: function(Value: Pointer; out Count: Cardinal): Integer; stdcall;
    JsSetPromiseContinuationCallback: function(Callback: TPromiseCallback; State: Pointer): Integer; stdcall;
    JsCreateFunction: function(Callback: TNativeCallback; State: Pointer; out Value: JsValueRef): Integer; stdcall;
    JsNumberToDouble: function(Value: JsValueRef; out Number: Double): Integer; stdcall;
    JsDoubleToNumber: function(Number: Double; out Value: JsValueRef): Integer; stdcall;
    JsCreateTypeError: function(Message: JsValueRef; out Value: JsValueRef): Integer; stdcall;
    JsSetException: function(Value: JsValueRef): Integer; stdcall;
    constructor Create(const DllPath: UnicodeString);
    destructor Destroy; override;
  end;

  TJsErrorInfo = record
    Code: Integer;
    Name, MessageText, Stack, Url, SourceLine: UnicodeString;
    Line, Column: Integer;
  end;

  TChakraEngine = class
  private
    FApi: TJsApi;
    FRuntime: JsRuntimeHandle;
    FContext: JsContextRef;
    FQueue: TList;
    FSourceId: NativeUInt;
    FCallbackError: UnicodeString;
    FStartMarker: UnicodeString;
    function ValueText(Value: JsValueRef): UnicodeString;
    function PropertyValue(Obj: JsValueRef; const Name: UnicodeString): JsValueRef;
    function PropertyText(Obj: JsValueRef; const Name: UnicodeString): UnicodeString;
    procedure CaptureError(Code: Integer);
    procedure ThrowNativeTypeError(const Text: UnicodeString);
    class procedure Enqueue(Task: JsValueRef; State: Pointer); static; stdcall;
    class function NativeAdd(Callee: JsValueRef; IsConstructCall: Boolean;
      Arguments: PJsArguments; ArgumentCount: Word; State: Pointer): JsValueRef; static; stdcall;
    class function NativeMarkStarted(Callee: JsValueRef; IsConstructCall: Boolean;
      Arguments: PJsArguments; ArgumentCount: Word; State: Pointer): JsValueRef; static; stdcall;
  public
    Error: TJsErrorInfo;
    JobsExecuted: Integer;
    PromiseAvailable: Boolean;
    constructor Create(const DllPath: UnicodeString; const StartMarker: UnicodeString = '');
    destructor Destroy; override;
    function Run(const Script, Url: UnicodeString; out Text: UnicodeString): Boolean;
    procedure SetGlobalString(const Name, Value: UnicodeString);
    function DrainPromises: Boolean;
    procedure Collect;
    procedure Check(Code: Integer; const Operation: UnicodeString);
  end;

function HostArchitecture: UnicodeString;

implementation

uses LabSupport;

procedure BindProc(var Target; Address: Pointer);
begin Move(Address,Target,SizeOf(Address)); end;

function HostArchitecture: UnicodeString;
begin
  {$IFDEF WIN64}Result := 'Win64';{$ELSE}Result := 'Win32';{$ENDIF}
end;

function TJsApi.Required(const Name: AnsiString): Pointer;
begin
  Result := GetProcAddress(FModule, PAnsiChar(Name));
  if Result = nil then
    raise Exception.Create('Missing JSRT export: ' + UnicodeString(Name));
end;

constructor TJsApi.Create(const DllPath: UnicodeString);
var Code: Cardinal;
begin
  inherited Create;
  FModule := LoadLibraryExW(PWideChar(DllPath), 0, LOAD_WITH_ALTERED_SEARCH_PATH);
  if FModule = 0 then
  begin
    Code := GetLastError;
    raise Exception.Create('Cannot load ' + DllPath + '. Windows error ' +
      IntToStr(Code) + ': ' + SysErrorMessage(Code) +
      '. Check EXE/DLL architecture and Visual C++ runtime dependencies.');
  end;
  BindProc(JsCreateRuntime, Required('JsCreateRuntime'));
  BindProc(JsCreateContext, Required('JsCreateContext'));
  BindProc(JsSetCurrentContext, Required('JsSetCurrentContext'));
  BindProc(JsDisposeRuntime, Required('JsDisposeRuntime'));
  BindProc(JsSetRuntimeMemoryLimit, Required('JsSetRuntimeMemoryLimit'));
  BindProc(JsCollectGarbage, Required('JsCollectGarbage'));
  BindProc(JsRunScript, Required('JsRunScript'));
  BindProc(JsConvertValueToString, Required('JsConvertValueToString'));
  BindProc(JsStringToPointer, Required('JsStringToPointer'));
  BindProc(JsPointerToString, Required('JsPointerToString'));
  BindProc(JsGetAndClearException, Required('JsGetAndClearException'));
  BindProc(JsGetAndClearExceptionWithMetadata, GetProcAddress(FModule, 'JsGetAndClearExceptionWithMetadata'));
  BindProc(JsGetPropertyIdFromName, Required('JsGetPropertyIdFromName'));
  BindProc(JsGetProperty, Required('JsGetProperty'));
  BindProc(JsSetProperty, Required('JsSetProperty'));
  BindProc(JsGetGlobalObject, Required('JsGetGlobalObject'));
  BindProc(JsGetUndefinedValue, Required('JsGetUndefinedValue'));
  BindProc(JsCallFunction, Required('JsCallFunction'));
  BindProc(JsAddRef, Required('JsAddRef'));
  BindProc(JsRelease, Required('JsRelease'));
  BindProc(JsSetPromiseContinuationCallback, GetProcAddress(FModule, 'JsSetPromiseContinuationCallback'));
  BindProc(JsCreateFunction, Required('JsCreateFunction'));
  BindProc(JsNumberToDouble, Required('JsNumberToDouble'));
  BindProc(JsDoubleToNumber, Required('JsDoubleToNumber'));
  BindProc(JsCreateTypeError, Required('JsCreateTypeError'));
  BindProc(JsSetException, Required('JsSetException'));
end;

destructor TJsApi.Destroy;
begin
  if FModule <> 0 then FreeLibrary(FModule);
  inherited;
end;

procedure TChakraEngine.Check(Code: Integer; const Operation: UnicodeString);
begin
  if Code <> 0 then raise Exception.Create(Operation + ': JSRT 0x' + IntToHex(Code, 8));
end;

constructor TChakraEngine.Create(const DllPath: UnicodeString; const StartMarker: UnicodeString);
var Global, Func, Value: JsValueRef; Id: JsPropertyIdRef; Text: UnicodeString;
begin
  inherited Create;
  FStartMarker := StartMarker;
  FQueue := TList.Create;
  FApi := TJsApi.Create(DllPath);
  Check(FApi.JsCreateRuntime($2, nil, FRuntime), 'JsCreateRuntime');
  Check(FApi.JsSetRuntimeMemoryLimit(FRuntime, 128 * 1024 * 1024), 'JsSetRuntimeMemoryLimit');
  Check(FApi.JsCreateContext(FRuntime, FContext), 'JsCreateContext');
  Check(FApi.JsSetCurrentContext(FContext), 'JsSetCurrentContext');
  PromiseAvailable := Assigned(FApi.JsSetPromiseContinuationCallback);
  if PromiseAvailable then
    Check(FApi.JsSetPromiseContinuationCallback(Enqueue, Self), 'Promise callback');
  Check(FApi.JsGetGlobalObject(Global), 'JsGetGlobalObject');
  Check(FApi.JsGetPropertyIdFromName('hostAdd', Id), 'Property id');
  Check(FApi.JsCreateFunction(NativeAdd, Self, Func), 'JsCreateFunction');
  Check(FApi.JsSetProperty(Global, Id, Func, True), 'Set hostAdd');
  Check(FApi.JsGetPropertyIdFromName('hostMarkStarted', Id), 'Property id');
  Check(FApi.JsCreateFunction(NativeMarkStarted, Self, Func), 'Create start marker callback');
  Check(FApi.JsSetProperty(Global, Id, Func, True), 'Set hostMarkStarted');
  Text := HostArchitecture;
  Check(FApi.JsGetPropertyIdFromName('__hostArchitecture', Id), 'Property id');
  Check(FApi.JsPointerToString(PWideChar(Text), Length(Text), Value), 'Architecture string');
  Check(FApi.JsSetProperty(Global, Id, Value, True), 'Set architecture');
  Check(FApi.JsGetPropertyIdFromName('__hostPointerBits', Id), 'Property id');
  Check(FApi.JsDoubleToNumber(SizeOf(Pointer) * 8, Value), 'Pointer bits');
  Check(FApi.JsSetProperty(Global, Id, Value, True), 'Set pointer bits');
end;

destructor TChakraEngine.Destroy;
var Count: Cardinal;
begin
  if Assigned(FApi) and (FContext <> nil) then
  begin
    FApi.JsSetCurrentContext(FContext);
    if Assigned(FQueue) then
      while FQueue.Count > 0 do
      begin
        FApi.JsRelease(FQueue[0], Count);
        FQueue.Delete(0);
      end;
    FApi.JsSetCurrentContext(nil);
  end;
  if Assigned(FApi) and (FRuntime <> nil) then FApi.JsDisposeRuntime(FRuntime);
  FQueue.Free;
  FApi.Free;
  inherited;
end;

function TChakraEngine.ValueText(Value: JsValueRef): UnicodeString;
var TextValue: JsValueRef; Data: PWideChar; Len: NativeUInt;
begin
  Result := '';
  if Value = nil then Exit;
  if FApi.JsConvertValueToString(Value, TextValue) <> 0 then Exit;
  if FApi.JsStringToPointer(TextValue, Data, Len) = 0 then
    SetString(Result, Data, Integer(Len));
end;

function TChakraEngine.PropertyValue(Obj: JsValueRef; const Name: UnicodeString): JsValueRef;
var Id: JsPropertyIdRef; Discard: JsValueRef;
begin
  Result := nil;
  if Obj = nil then Exit;
  if FApi.JsGetPropertyIdFromName(PWideChar(Name), Id) <> 0 then Exit;
  if FApi.JsGetProperty(Obj, Id, Result) <> 0 then
  begin
    FApi.JsGetAndClearException(Discard);
    Result := nil;
  end;
end;

function TChakraEngine.PropertyText(Obj: JsValueRef; const Name: UnicodeString): UnicodeString;
begin
  Result := ValueText(PropertyValue(Obj, Name));
end;

procedure TChakraEngine.CaptureError(Code: Integer);
var ExValue: JsValueRef; CaptureCode: Integer; Rooted: Boolean; Count: Cardinal;
begin
  Error.Code := Code;
  Error.Name := 'JsrtError';
  Error.MessageText := 'JSRT 0x' + IntToHex(Code, 8);
  Error.Stack := ''; Error.Url := ''; Error.SourceLine := '';
  Error.Line := 0; Error.Column := 0;
  ExValue := nil;
  // The metadata API can consume an exception and still fail in ChakraCore 1.11.24.
  // Retrieve the actual exception directly; do not try to extract it a second time.
  CaptureCode := FApi.JsGetAndClearException(ExValue);
  if CaptureCode <> 0 then
  begin
    Error.MessageText := Error.MessageText + '; JsGetAndClearException 0x' + IntToHex(CaptureCode, 8);
    Exit;
  end;
  if ExValue = nil then Exit;
  Rooted := FApi.JsAddRef(ExValue, Count) = 0;
  try
    Error.Name := PropertyText(ExValue, 'name');
    Error.MessageText := PropertyText(ExValue, 'message');
    Error.Stack := PropertyText(ExValue, 'stack');
    if (Error.Name = '') or (Error.Name = 'undefined') then Error.Name := 'ThrownValue';
    if (Error.MessageText = '') or (Error.MessageText = 'undefined') then
      Error.MessageText := ValueText(ExValue);
  finally if Rooted then FApi.JsRelease(ExValue, Count); end;
end;

procedure TChakraEngine.SetGlobalString(const Name, Value: UnicodeString);
var Global, JsText: JsValueRef; Id: JsPropertyIdRef;
begin
  Check(FApi.JsSetCurrentContext(FContext), 'Select context');
  Check(FApi.JsGetGlobalObject(Global), 'Get global object');
  Check(FApi.JsGetPropertyIdFromName(PWideChar(Name), Id), 'Get input property');
  Check(FApi.JsPointerToString(PWideChar(Value), Length(Value), JsText), 'Create input string');
  Check(FApi.JsSetProperty(Global, Id, JsText, True), 'Set input string');
end;

function TChakraEngine.Run(const Script, Url: UnicodeString; out Text: UnicodeString): Boolean;
var Value: JsValueRef; Code: Integer; Count: Cardinal;
begin
  Text := '';
  Inc(FSourceId);
  Code := FApi.JsRunScript(PWideChar(Script), FSourceId, PWideChar(Url), Value);
  Result := Code = 0;
  if not Result then begin CaptureError(Code); Exit; end;
  Check(FApi.JsAddRef(Value, Count), 'Root script result');
  try Text := ValueText(Value);
  finally FApi.JsRelease(Value, Count); end;
end;

class procedure TChakraEngine.Enqueue(Task: JsValueRef; State: Pointer);
var Engine: TChakraEngine; Count: Cardinal; Rooted: Boolean;
begin
  Engine := TChakraEngine(State);
  Rooted := False;
  try
    if Engine.FQueue.Count >= 10000 then
    begin Engine.FCallbackError := 'Promise queue exceeded 10000 pending jobs'; Exit; end;
    if Engine.FApi.JsAddRef(Task, Count) <> 0 then
    begin Engine.FCallbackError := 'JsAddRef failed in Promise callback'; Exit; end;
    Rooted := True;
    Engine.FQueue.Add(Task);
  except
    if Rooted then Engine.FApi.JsRelease(Task, Count);
    Engine.FCallbackError := 'Cannot enqueue Promise job';
  end;
end;

function TChakraEngine.DrainPromises: Boolean;
var Task, Global, Value: JsValueRef; Code: Integer; Count: Cardinal;
begin
  Result := False;
  if FCallbackError <> '' then raise Exception.Create(FCallbackError);
  Check(FApi.JsGetGlobalObject(Global), 'Global for Promise callback');
  while FQueue.Count > 0 do
  begin
    if JobsExecuted >= 10000 then raise Exception.Create('Promise execution exceeded 10000 jobs');
    Task := FQueue[0]; FQueue.Delete(0);
    try
      Code := FApi.JsCallFunction(Task, @Global, 1, Value);
      Inc(JobsExecuted);
      if Code <> 0 then begin CaptureError(Code); Exit; end;
    finally FApi.JsRelease(Task, Count); end;
    if FCallbackError <> '' then raise Exception.Create(FCallbackError);
  end;
  Result := True;
end;

procedure TChakraEngine.ThrowNativeTypeError(const Text: UnicodeString);
var Msg, ErrorValue: JsValueRef;
begin
  if FApi.JsPointerToString(PWideChar(Text), Length(Text), Msg) <> 0 then Exit;
  if FApi.JsCreateTypeError(Msg, ErrorValue) <> 0 then Exit;
  FApi.JsSetException(ErrorValue);
end;

class function TChakraEngine.NativeAdd(Callee: JsValueRef; IsConstructCall: Boolean;
  Arguments: PJsArguments; ArgumentCount: Word; State: Pointer): JsValueRef;
var Engine: TChakraEngine; A, B: Double;
begin
  Engine := TChakraEngine(State);
  Result := nil;
  try
    if IsConstructCall or (ArgumentCount <> 3) then
    begin Engine.ThrowNativeTypeError('hostAdd expects exactly two numeric arguments'); Exit; end;
    if (Engine.FApi.JsNumberToDouble(Arguments^[1], A) <> 0) or
       (Engine.FApi.JsNumberToDouble(Arguments^[2], B) <> 0) then
    begin Engine.ThrowNativeTypeError('hostAdd arguments must be numbers'); Exit; end;
    if Engine.FApi.JsDoubleToNumber(A+B, Result) <> 0 then Result := nil;
  except
    Engine.ThrowNativeTypeError('Unexpected native callback failure');
    Result := nil;
  end;
end;

procedure TChakraEngine.Collect;
begin
  Check(FApi.JsCollectGarbage(FRuntime), 'JsCollectGarbage');
end;

class function TChakraEngine.NativeMarkStarted(Callee: JsValueRef; IsConstructCall: Boolean;
  Arguments: PJsArguments; ArgumentCount: Word; State: Pointer): JsValueRef;
var Engine: TChakraEngine;
begin
  Engine := TChakraEngine(State); Result := nil;
  try
    if Engine.FStartMarker <> '' then SaveUtf8(Engine.FStartMarker, 'JavaScript called hostMarkStarted');
    Engine.FApi.JsGetUndefinedValue(Result);
  except
    Engine.ThrowNativeTypeError('Cannot write watchdog start marker');
    Result := nil;
  end;
end;

end.
