unit OrderWindow;
{$IFDEF FPC}{$mode delphiunicode}{$ENDIF}
interface
procedure RunOrderWindow;
implementation
uses Windows,
  {$IFNDEF FPC}Winapi.Messages,{$ENDIF}
  SysUtils, Classes, OrderCore, OrderTests, ChakraApi, LabSupport;
const
  ID_EXAMPLE=100; ID_CALC=101; ID_TEN=102; ID_TWENTY=103; ID_SAVE=104;
  ID_RELOAD=105; ID_BROKEN=106; ID_TEST=107; ID_FOLDER=108;
type
  TShellExecute=function(Window:HWND;Operation,FileName,Parameters,Directory:PWideChar;Show:Integer):NativeInt; stdcall;
var
  Main,Examples,InputEdit,RuleEdit,OutputEdit,InputLabel,RuleLabel,OutputLabel,Info:HWND;
  Buttons:array[0..7] of HWND;
  UiFont,CodeFont:HFONT;
  Root,LastFolder,ExeHash,LoadedRule:UnicodeString;
  Calculator:TOrderCalculator;

function GetText(Control:HWND):UnicodeString;
var N:Integer;
begin N:=GetWindowTextLengthW(Control); SetLength(Result,N+1); N:=GetWindowTextW(Control,PWideChar(Result),N+1);SetLength(Result,N);end;
procedure Put(Control:HWND;const Text:UnicodeString);
var Display:UnicodeString;
begin
  Display:=StringReplace(Text,#13#10,#10,[rfReplaceAll]);
  Display:=StringReplace(Display,#13,#10,[rfReplaceAll]);
  Display:=StringReplace(Display,#10,#13#10,[rfReplaceAll]);
  SetWindowTextW(Control,PWideChar(Display));
end;
function NormalizedLines(const Text:UnicodeString):UnicodeString;
begin
  Result:=StringReplace(Text,#13#10,#10,[rfReplaceAll]);
  Result:=StringReplace(Result,#13,#10,[rfReplaceAll]);
end;
function Control(const Kind,Text:UnicodeString;Style:Cardinal;Id:Integer;Code:Boolean=False):HWND;
begin
  Result:=CreateWindowExW(0,PWideChar(Kind),PWideChar(Text),WS_CHILD or WS_VISIBLE or Style,
    0,0,0,0,Main,HMENU(NativeUInt(Id)),HInstance,nil);
  if Result=0 then RaiseLastOSError;
  if Code then SendMessageW(Result,WM_SETFONT,WPARAM(CodeFont),1)
  else SendMessageW(Result,WM_SETFONT,WPARAM(UiFont),1);
end;
procedure Layout;
var R:TRect; W,H,Half,EditorH,I,BW:Integer;
begin
  GetClientRect(Main,R); W:=R.Right; H:=R.Bottom; Half:=(W-36) div 2;
  MoveWindow(Info,12,10,W-24,24,True);
  MoveWindow(Examples,12,40,260,220,True);
  BW:=(W-296) div 4;
  for I:=0 to 3 do MoveWindow(Buttons[I],284+I*BW,39,BW-6,30,True);
  BW:=(W-24) div 4;
  for I:=4 to 7 do MoveWindow(Buttons[I],12+(I-4)*BW,77,BW-6,30,True);
  MoveWindow(InputLabel,12,116,Half,23,True);
  MoveWindow(RuleLabel,24+Half,116,Half,23,True);
  EditorH:=(H-190) div 2;
  MoveWindow(InputEdit,12,141,Half,EditorH,True);
  MoveWindow(RuleEdit,24+Half,141,Half,EditorH,True);
  MoveWindow(OutputLabel,12,149+EditorH,W-24,23,True);
  MoveWindow(OutputEdit,12,175+EditorH,W-24,H-187-EditorH,True);
end;
procedure LoadExample;
const Names:array[0..4] of PWideChar=('order_6000','order_400','order_boundary','order_invalid','order_multi');
var I:Integer;
begin
  I:=SendMessageW(Examples,CB_GETCURSEL,0,0); if (I<0) or (I>4) then I:=0;
  Put(InputEdit,LoadUtf8(Root+'\data\'+UnicodeString(Names[I])+'.json'));
end;
procedure UseRule(const Name:UnicodeString);
var Text:UnicodeString;
begin
  Text:=LoadUtf8(Root+'\scripts\'+Name); SaveUtf8(RulePath(Root),Text); Put(RuleEdit,Text); LoadedRule:=Text;
  Put(OutputEdit,'Сохранён файл '+RulePath(Root)+#13#10+'Нажмите «Рассчитать». EXE не пересобирался.');
end;
procedure Calculate;
var R:TOrderResult; Folder,Text:UnicodeString;
begin
  if NormalizedLines(GetText(RuleEdit))<>NormalizedLines(LoadedRule) then
  begin Put(OutputEdit,'В правиле есть несохранённые изменения. Нажмите «Сохранить JS», затем «Рассчитать».'); Exit; end;
  if Calculator=nil then Calculator:=TOrderCalculator.Create(Root);
  Text:=LoadUtf8(RulePath(Root)); Put(RuleEdit,Text); LoadedRule:=Text;
  SaveUtf8(Root+'\data\current_order.json',GetText(InputEdit));
  R:=Calculator.Calculate(GetText(InputEdit),Text,RulePath(Root));
  Folder:=NewResultsFolder(Root); LastFolder:=Folder;
  SaveUtf8(Folder+'\order.json',GetText(InputEdit)); SaveUtf8(Folder+'\pricing.js',Text);
  if R.Ok then Text:='РАСЧЁТ ВЫПОЛНЕН'+#13#10+R.Summary+#13#10+#13#10+R.JsonText
  else Text:='ОШИБКА РАСЧЁТА'+#13#10+R.ErrorName+': '+R.ErrorMessage+#13#10+
    'Исправьте данные или правило и повторите расчёт в этом же окне.';
  Text:=Text+#13#10+#13#10+'Платформа: '+HostArchitecture+#13#10+
    'EXE SHA-256 при старте: '+ExeHash+#13#10+'EXE SHA-256 сейчас: '+FileSha256(ParamStr(0))+#13#10+
    'JS SHA-256: '+FileSha256(RulePath(Root))+#13#10+'Результаты: '+Folder;
  SaveUtf8(Folder+'\result.txt',Text);
  if R.Ok then SaveUtf8(Folder+'\result.json',R.JsonText);
  Put(OutputEdit,Text);
end;
procedure OpenResults;
var M:HMODULE; Exec:TShellExecute; Address:Pointer; Path:UnicodeString;
begin
  Path:=LastFolder; if Path='' then Path:=Root+'\results';
  ForceDirectories(Path); M:=LoadLibraryW('shell32.dll'); if M=0 then RaiseLastOSError;
  try
    Address:=GetProcAddress(M,'ShellExecuteW'); Move(Address,Exec,SizeOf(Address));
    if not Assigned(Exec) then raise Exception.Create('ShellExecuteW недоступен');
    if Exec(Main,'open',PWideChar(Path),nil,nil,SW_SHOWNORMAL)<=32 then raise Exception.Create('Не удалось открыть '+Path);
  finally FreeLibrary(M); end;
end;
procedure Action(Id:Integer);
var Lines:TStringList;
begin
  case Id of
    ID_CALC: Calculate;
    ID_TEN: UseRule('pricing_10.js');
    ID_TWENTY: UseRule('pricing_20.js');
    ID_SAVE: begin LoadedRule:=GetText(RuleEdit);SaveUtf8(RulePath(Root),LoadedRule);Put(OutputEdit,'Файл pricing.js сохранён. Нажмите «Рассчитать».');end;
    ID_RELOAD: begin LoadedRule:=LoadUtf8(RulePath(Root));Put(RuleEdit,LoadedRule);Put(OutputEdit,'Файл pricing.js перечитан с диска.');end;
    ID_BROKEN: UseRule('broken.js');
    ID_TEST: begin
      Lines:=TStringList.Create; EnableWindow(Main,False);
      try
        Put(OutputEdit,'Выполняются 30 проверок...'); UpdateWindow(Main);
        RunSuite(Root,Lines,LastFolder); Put(OutputEdit,Lines.Text);
      finally EnableWindow(Main,True); SetForegroundWindow(Main); Lines.Free; end;
    end;
    ID_FOLDER: OpenResults;
  end;
end;
function WindowProc(Window:HWND;Message:UINT;WParam:WPARAM;LParam:LPARAM):LRESULT; stdcall;
var Id,Notice:Integer; MinInfo:PMinMaxInfo;
begin
  Result:=0;
  try
    case Message of
      WM_SIZE: begin if InputEdit<>0 then Layout; Exit; end;
      WM_GETMINMAXINFO: begin MinInfo:=PMinMaxInfo(LParam); MinInfo^.ptMinTrackSize.X:=940;MinInfo^.ptMinTrackSize.Y:=650;Exit;end;
      WM_COMMAND: begin
        Id:=WParam and $FFFF; Notice:=(WParam shr 16) and $FFFF;
        if (Id=ID_EXAMPLE) and (Notice=CBN_SELCHANGE) then LoadExample
        else if Notice=BN_CLICKED then Action(Id);
        Exit;
      end;
      WM_DESTROY: begin PostQuitMessage(0); Exit; end;
    end;
    Result:=DefWindowProcW(Window,Message,WParam,LParam);
  except on E:Exception do begin Put(OutputEdit,E.ClassName+': '+E.Message); MessageBoxW(Window,PWideChar(E.Message),'Ошибка',MB_OK or MB_ICONERROR);end;end;
end;
procedure RunOrderWindow;
var Cls:TWndClassW; Msg:TMsg; I:Integer;
const ClassName:PWideChar='ChakraOrderDiscountWindow';
  Captions:array[0..7] of PWideChar=('Рассчитать','Правило 10%','Правило 20%','Сохранить JS','Перечитать JS','Ошибочный JS','Все 30 тестов','Открыть результаты');
  Ids:array[0..7] of Integer=(ID_CALC,ID_TEN,ID_TWENTY,ID_SAVE,ID_RELOAD,ID_BROKEN,ID_TEST,ID_FOLDER);
  ExampleText:array[0..4] of PWideChar=('Заказ на 6000,00','Заказ на 400,00','Граница 5000,00','Ошибка: количество 0','Несколько товаров');
begin
  Root:=FindRoot; LastFolder:=''; Calculator:=nil; ExeHash:=FileSha256(ParamStr(0));
  UiFont:=CreateFontW(-16,0,0,0,FW_NORMAL,0,0,0,DEFAULT_CHARSET,OUT_DEFAULT_PRECIS,CLIP_DEFAULT_PRECIS,DEFAULT_QUALITY,DEFAULT_PITCH,'Segoe UI');
  CodeFont:=CreateFontW(-15,0,0,0,FW_NORMAL,0,0,0,DEFAULT_CHARSET,OUT_DEFAULT_PRECIS,CLIP_DEFAULT_PRECIS,DEFAULT_QUALITY,FIXED_PITCH,'Courier New');
  FillChar(Cls,SizeOf(Cls),0); Cls.lpfnWndProc:=@WindowProc;Cls.hInstance:=HInstance;
  Cls.hCursor:=LoadCursor(0,IDC_ARROW);Cls.hbrBackground:=HBRUSH(COLOR_BTNFACE+1);Cls.lpszClassName:=ClassName;
  if RegisterClassW(Cls)=0 then RaiseLastOSError;
  try
    Main:=CreateWindowExW(0,ClassName,PWideChar('ChakraCore — расчёт заказа — '+HostArchitecture),
      WS_OVERLAPPEDWINDOW,Integer(CW_USEDEFAULT),Integer(CW_USEDEFAULT),1120,820,0,0,HInstance,nil);
    if Main=0 then RaiseLastOSError;
    Info:=Control('STATIC','Цены в JSON заданы в копейках. Активный файл: scripts\pricing.js. После редактирования нажмите «Сохранить JS».',0,0);
    Examples:=Control('COMBOBOX','',CBS_DROPDOWNLIST or WS_VSCROLL or WS_TABSTOP,ID_EXAMPLE);
    for I:=0 to 4 do SendMessageW(Examples,CB_ADDSTRING,0,LPARAM(ExampleText[I]));
    SendMessageW(Examples,CB_SETCURSEL,0,0);
    for I:=0 to 7 do Buttons[I]:=Control('BUTTON',UnicodeString(Captions[I]),BS_PUSHBUTTON or WS_TABSTOP,Ids[I]);
    InputLabel:=Control('STATIC','Входные данные заказа (JSON)',0,0);
    RuleLabel:=Control('STATIC','Правило расчёта (JavaScript)',0,0);
    OutputLabel:=Control('STATIC','Результат, ошибки и контрольные суммы EXE',0,0);
    InputEdit:=Control('EDIT','',WS_BORDER or WS_VSCROLL or WS_HSCROLL or ES_MULTILINE or ES_AUTOVSCROLL or ES_AUTOHSCROLL or WS_TABSTOP,0,True);
    RuleEdit:=Control('EDIT','',WS_BORDER or WS_VSCROLL or WS_HSCROLL or ES_MULTILINE or ES_AUTOVSCROLL or ES_AUTOHSCROLL or WS_TABSTOP,0,True);
    OutputEdit:=Control('EDIT','',WS_BORDER or WS_VSCROLL or WS_HSCROLL or ES_MULTILINE or ES_AUTOVSCROLL or ES_AUTOHSCROLL or ES_READONLY,0,True);
    SendMessageW(InputEdit,EM_LIMITTEXT,1024*1024,0);SendMessageW(RuleEdit,EM_LIMITTEXT,1024*1024,0);SendMessageW(OutputEdit,EM_LIMITTEXT,4*1024*1024,0);
    LoadExample; LoadedRule:=LoadUtf8(RulePath(Root));Put(RuleEdit,LoadedRule);
    Put(OutputEdit,'Выберите заказ и нажмите «Рассчитать». Для первого опыта используйте заказ на 6000,00 и правило 10%.');
    Layout; ShowWindow(Main,SW_SHOW); UpdateWindow(Main);
    while Integer(GetMessageW(Msg,0,0,0))>0 do
      if not IsDialogMessageW(Main,Msg) then begin TranslateMessage(Msg);DispatchMessageW(Msg);end;
  finally Calculator.Free; DeleteObject(UiFont);DeleteObject(CodeFont);UnregisterClassW(ClassName,HInstance);end;
end;
end.
