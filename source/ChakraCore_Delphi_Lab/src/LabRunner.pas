unit LabRunner;
{$IFDEF FPC}{$mode delphiunicode}{$ENDIF}

interface
procedure RunLab;

implementation

uses Windows, SysUtils, Classes, ChakraApi, LabSupport;

type
  TTestDef=record
    Id,Group,Tier,Mode,FileName,Expected,Title,Explanation:UnicodeString;
    Timeout:Cardinal;
  end;
  TTestDefs=array of TTestDef;
  TTestResult=record
    Test:TTestDef;
    Status,Actual,MessageText,ErrorName,Stack,Url,SourceLine,Source:UnicodeString;
    ApiCode,Line,Column,GeneratedLine,Jobs:Integer;
    Milliseconds:Double;
  end;
  TResults=array of TTestResult;

function FindRoot:UnicodeString;
var P:UnicodeString;I:Integer;
begin
  P:=ExcludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0)));
  for I:=0 to 4 do
  begin
    if FileExists(P+'\tests\manifest.tsv') then begin Result:=P;Exit;end;
    P:=ExtractFileDir(P);
  end;
  raise Exception.Create('Cannot find tests\manifest.tsv. Keep the extracted project tree together.');
end;

procedure LoadManifest(const Root:UnicodeString;out Tests:TTestDefs);
var Lines,Fields:TStringList;I,J:Integer;
begin
  Lines:=TStringList.Create;Fields:=TStringList.Create;
  try
    Lines.Text:=LoadUtf8(Root+'\tests\manifest.tsv');
    Fields.StrictDelimiter:=True;Fields.Delimiter:=#9;Fields.QuoteChar:=#0;
    SetLength(Tests,0);
    for I:=1 to Lines.Count-1 do
    begin
      if Trim(Lines[I])='' then Continue;
      Fields.DelimitedText:=Lines[I];
      if Fields.Count<>9 then raise Exception.Create('Manifest field count at line '+IntToStr(I+1));
      J:=Length(Tests);SetLength(Tests,J+1);
      Tests[J].Id:=Fields[0];Tests[J].Group:=Fields[1];Tests[J].Tier:=Fields[2];
      Tests[J].Mode:=Fields[3];Tests[J].Timeout:=StrToInt(Fields[4]);
      Tests[J].FileName:=StringReplace(Fields[5],'/','\',[rfReplaceAll]);
      Tests[J].Expected:=Fields[6];Tests[J].Title:=Fields[7];Tests[J].Explanation:=Fields[8];
      if (Tests[J].Timeout<500) or (Tests[J].Timeout>120000) then
        raise Exception.Create('Invalid timeout for '+Tests[J].Id);
      if not FileExists(Root+'\tests\'+Tests[J].FileName) then
        raise Exception.Create('Missing test file '+Tests[J].FileName);
    end;
    if Length(Tests)=0 then raise Exception.Create('Manifest has no tests');
  finally Fields.Free;Lines.Free;end;
end;

procedure Put(Packet:TStrings;const Key,Value:UnicodeString);
begin Packet.Add(Key+'='+EscapeLine(Value));end;

function Get(Packet:TStrings;const Key:UnicodeString):UnicodeString;
begin Result:=UnescapeLine(Packet.Values[Key]);end;

procedure SavePacket(const Path:UnicodeString;const R:TTestResult);
var P:TStringList;
begin
  P:=TStringList.Create;
  try
    Put(P,'status',R.Status);Put(P,'actual',R.Actual);Put(P,'message',R.MessageText);
    Put(P,'error_name',R.ErrorName);Put(P,'stack',R.Stack);Put(P,'url',R.Url);
    Put(P,'source_line',R.SourceLine);Put(P,'api_code',IntToStr(R.ApiCode));
    Put(P,'source',R.Source);Put(P,'generated_line',IntToStr(R.GeneratedLine));
    Put(P,'line',IntToStr(R.Line));Put(P,'column',IntToStr(R.Column));
    Put(P,'jobs',IntToStr(R.Jobs));Put(P,'elapsed_ms',DecimalText(R.Milliseconds));
    SaveUtf8(Path+'.tmp',P.Text);
    if not MoveFileExW(PWideChar(Path+'.tmp'),PWideChar(Path),$1 or $8) then
      raise Exception.Create('Cannot finalize worker packet: '+SysErrorMessage(GetLastError));
  finally P.Free;end;
end;

procedure ReadPacket(const Path:UnicodeString;var R:TTestResult);
var P:TStringList;FS:TFormatSettings;
begin
  P:=TStringList.Create;
  try
    P.Text:=LoadUtf8(Path);
    R.Status:=Get(P,'status');R.Actual:=Get(P,'actual');R.MessageText:=Get(P,'message');
    R.ErrorName:=Get(P,'error_name');R.Stack:=Get(P,'stack');R.Url:=Get(P,'url');
    R.SourceLine:=Get(P,'source_line');R.ApiCode:=StrToIntDef(Get(P,'api_code'),0);
    R.Source:=Get(P,'source');R.GeneratedLine:=StrToIntDef(Get(P,'generated_line'),0);
    R.Line:=StrToIntDef(Get(P,'line'),0);R.Column:=StrToIntDef(Get(P,'column'),0);
    R.Jobs:=StrToIntDef(Get(P,'jobs'),0);
    GetLocaleFormatSettings(LOCALE_USER_DEFAULT,FS);FS.DecimalSeparator:='.';
    R.Milliseconds:=StrToFloatDef(Get(P,'elapsed_ms'),0,FS);
    if (R.Status<>'PASS') and (R.Status<>'FAIL') and (R.Status<>'UNSUPPORTED') and
      (R.Status<>'ERROR') and (R.Status<>'HOST_UNAVAILABLE') then
      raise Exception.Create('Invalid worker status in '+Path);
  finally P.Free;end;
end;

procedure CopyError(Engine:TChakraEngine;var R:TTestResult);
begin
  R.ApiCode:=Engine.Error.Code;R.ErrorName:=Engine.Error.Name;
  R.MessageText:=Engine.Error.MessageText;R.Stack:=Engine.Error.Stack;
  R.Url:=Engine.Error.Url;R.SourceLine:=Engine.Error.SourceLine;
  R.Line:=Engine.Error.Line;R.Column:=Engine.Error.Column;
  R.GeneratedLine:=R.Line;
  if SameText(R.Url,R.Test.FileName) and (R.Line>0) then Dec(R.Line);
end;

function SerializedScript(const Body:UnicodeString):UnicodeString;
begin
  Result:='(function(){var actual=(function(){'+#10+Body+#10+
    '})();return actual===undefined?"undefined":JSON.stringify(actual);})();';
end;

procedure Worker(const Root:UnicodeString;Index:Integer;const PacketPath,DllPath:UnicodeString);
var Tests:TTestDefs;R:TTestResult;Engine:TChakraEngine;Body,Script,Text:UnicodeString;
  Success,ExpectedError,Started:Boolean;StartTick,EndTick,Frequency:Int64;
begin
  LoadManifest(Root,Tests);
  if (Index<0) or (Index>=Length(Tests)) then raise Exception.Create('Invalid worker test index');
  R.Test:=Tests[Index];R.Status:='ERROR';R.Milliseconds:=0;R.Jobs:=0;
  R.ApiCode:=0;R.Line:=0;R.Column:=0;R.GeneratedLine:=0;Engine:=nil;Started:=False;
  QueryPerformanceFrequency(Frequency);
  try
    Body:=LoadUtf8(Root+'\tests\'+R.Test.FileName);
    R.Source:=Body;
    Engine:=TChakraEngine.Create(DllPath,PacketPath+'.started');
    if ((R.Test.Mode='async') or (R.Test.Mode='nopump')) and not Engine.PromiseAvailable then
    begin
      R.Status:='HOST_UNAVAILABLE';R.MessageText:='DLL does not export JsSetPromiseContinuationCallback';
    end
    else
    begin
      if R.Test.Mode<>'watchdog' then SaveUtf8(PacketPath+'.started','worker_ready_for_script');
      QueryPerformanceCounter(StartTick);Started:=True;
      if (R.Test.Mode='async') or (R.Test.Mode='nopump') then
      begin
        Script:='var __labActual;'+#10+Body;
        Success:=Engine.Run(Script,R.Test.FileName,Text);
        if Success and (R.Test.Mode='async') then Success:=Engine.DrainPromises;
        if Success then Success:=Engine.Run(
          '__labActual===undefined?"undefined":JSON.stringify(__labActual);',R.Test.Id+'_result.js',Text);
      end
      else
      begin
        Script:=SerializedScript(Body);
        Success:=Engine.Run(Script,R.Test.FileName,Text);
      end;
      if R.Test.Mode='recovery' then
      begin
        if not Success and (Engine.Error.Name='Error') then
        begin
          CopyError(Engine,R);
          Success:=Engine.Run('JSON.stringify(6*7);',R.Test.Id+'_after_clear.js',Text);
        end
        else begin Success:=False;R.MessageText:='Initial Error was not observed';end;
      end;
      if Success and (R.Test.Mode='gc') then
      begin
        Engine.Collect;
        Success:=Engine.Run('JSON.stringify(6*7);',R.Test.Id+'_after_gc.js',Text);
      end;
      R.Jobs:=Engine.JobsExecuted;
      ExpectedError:=Pos('throw:',R.Test.Mode)=1;
      if Success then
      begin
        R.Actual:=Text;
        if ExpectedError then
        begin R.Status:='FAIL';R.MessageText:='Expected exception did not occur';end
        else if R.Test.Mode='watchdog' then
        begin R.Status:='FAIL';R.MessageText:='Infinite-loop worker unexpectedly returned';end
        else if Text=R.Test.Expected then R.Status:='PASS'
        else begin R.Status:='FAIL';R.MessageText:='Actual value differs from expected';end;
      end
      else
      begin
        CopyError(Engine,R);R.Actual:=R.ErrorName;
        if ExpectedError and (R.ErrorName=Copy(R.Test.Mode,7,100)) then
          R.Status:='PASS'
        else if (R.Test.Tier='feature') and
          ((R.ApiCode=$30002) or (R.ErrorName='UnsupportedFeature') or
           (R.ErrorName='SyntaxError')) then
          R.Status:='UNSUPPORTED'
        else R.Status:='FAIL';
      end;
    end;
  except
    on E:Exception do
    begin R.Status:='ERROR';R.ErrorName:=E.ClassName;R.MessageText:=E.Message;end;
  end;
  if Started then
  begin QueryPerformanceCounter(EndTick);R.Milliseconds:=(EndTick-StartTick)*1000.0/Frequency;end;
  Engine.Free;
  SavePacket(PacketPath,R);
end;

function Quote(const S:UnicodeString):UnicodeString;
begin
  if Pos('"',S)>0 then raise Exception.Create('Quote is not allowed in a process argument');
  Result:='"'+S+'"';
end;

procedure RunChild(const Root,DllPath,Folder:UnicodeString;Index:Integer;var R:TTestResult);
var Startup:TStartupInfoW;Proc:TProcessInformation;Command,PacketPath:UnicodeString;
  WaitResult,ChildCode:Cardinal;StartTick,EndTick,Frequency:Int64;
begin
  PacketPath:=Folder+'\packets\'+R.Test.Id+'.txt';
  ForceDirectories(ExtractFileDir(PacketPath));
  Command:=Quote(ParamStr(0))+' /worker '+Quote(Root)+' '+IntToStr(Index)+' '+Quote(PacketPath)+' '+Quote(DllPath);
  FillChar(Startup,SizeOf(Startup),0);Startup.cb:=SizeOf(Startup);
  FillChar(Proc,SizeOf(Proc),0);
  UniqueString(Command);QueryPerformanceFrequency(Frequency);QueryPerformanceCounter(StartTick);
  if not CreateProcessW(nil,PWideChar(Command),nil,nil,False,CREATE_NO_WINDOW,nil,PWideChar(Root),Startup,Proc) then
    raise Exception.Create('Cannot create worker: '+SysErrorMessage(GetLastError));
  try
    WaitResult:=WaitForSingleObject(Proc.hProcess,R.Test.Timeout);
    if WaitResult=WAIT_TIMEOUT then
    begin
      TerminateProcess(Proc.hProcess,124);
      WaitForSingleObject(Proc.hProcess,5000);
      R.Status:='TIMEOUT';R.Actual:='TIMEOUT';
      R.MessageText:='Worker exceeded '+IntToStr(R.Test.Timeout)+' ms; process was terminated';
      if R.Test.Mode='watchdog' then
      begin
        if FileExists(PacketPath+'.started') then
        begin R.Status:='PASS';R.MessageText:='Watchdog stopped a worker after confirmed script entry';end
        else begin R.Status:='ERROR';R.MessageText:='Worker timed out before script entry; watchdog test is inconclusive';end;
      end;
      QueryPerformanceCounter(EndTick);R.Milliseconds:=(EndTick-StartTick)*1000.0/Frequency;
      SavePacket(PacketPath,R);
    end
    else if WaitResult=WAIT_OBJECT_0 then
    begin
      GetExitCodeProcess(Proc.hProcess,ChildCode);
      if FileExists(PacketPath) then ReadPacket(PacketPath,R)
      else
      begin R.Status:='ERROR';R.MessageText:='Worker exited without a result packet; process exit '+IntToStr(ChildCode);end;
    end
    else raise Exception.Create('WaitForSingleObject failed: '+SysErrorMessage(GetLastError));
  finally CloseHandle(Proc.hThread);CloseHandle(Proc.hProcess);end;
end;

function Csv(const Text:UnicodeString):UnicodeString;
begin Result:='"'+StringReplace(Text,'"','""',[rfReplaceAll])+'"';end;

function CountStatus(const Results:TResults;const Status:UnicodeString):Integer;
var I:Integer;
begin Result:=0;for I:=0 to High(Results) do if Results[I].Status=Status then Inc(Result);end;

procedure WriteReports(const Root,Folder,DllPath,Fatal:UnicodeString;const Results:TResults);
var J,H,T,C,Code,Metadata,Stats,Status,Item,ClassName:UnicodeString;
  I,K:Integer;R:TTestResult;
  States:array[0..5] of UnicodeString;
begin
  States[0]:='PASS';States[1]:='FAIL';States[2]:='UNSUPPORTED';States[3]:='ERROR';States[4]:='TIMEOUT';States[5]:='HOST_UNAVAILABLE';
  Metadata:='architecture='+HostArchitecture+#13#10+'compiler='+CompilerDescription+#13#10+
    'os='+WindowsDescription+#13#10+'system='+SystemDescription+#13#10+
    'dll='+DllPath+#13#10+'dll_version='+FileVersion(DllPath)+#13#10+
    'dll_sha256='+FileSha256(DllPath)+#13#10+
    'manifest_sha256='+FileSha256(Root+'\tests\manifest.tsv')+#13#10+
    'jsrt_memory_limit_mib=128'+#13#10+'max_promise_jobs=10000'+#13#10+
    'timestamp_local='+FormatDateTime('yyyy-mm-dd hh:nn:ss',Now)+#13#10;
  if Fatal<>'' then Metadata:=Metadata+'blocked_reason='+Fatal+#13#10;
  SaveUtf8(Folder+'\environment.txt',Metadata);
  J:='{'+#10+'"schema_version":1,"suite_version":"2.0","architecture":'+Json(HostArchitecture)+
    ',"compiler":'+Json(CompilerDescription)+',"os":'+Json(WindowsDescription)+
    ',"system":'+Json(SystemDescription)+',"dll_path":'+Json(DllPath)+
    ',"dll_version":'+Json(FileVersion(DllPath))+',"dll_sha256":'+Json(FileSha256(DllPath))+
    ',"manifest_sha256":'+Json(FileSha256(Root+'\tests\manifest.tsv'))+
    ',"blocked_reason":'+Json(Fatal)+',"results":['+#10;
  T:='ChakraCore Delphi Lab 2.0'+#13#10+Metadata+#13#10;
  C:='id;group;tier;mode;status;expected;actual;elapsed_ms;promise_jobs;error_name;api_code;line;column;message;source_url'+#13#10;
  Stats:='';for K:=0 to High(States) do Stats:=Stats+States[K]+'='+IntToStr(CountStatus(Results,States[K]))+'  ';
  T:=T+Stats+#13#10+#13#10;
  H:='<!doctype html><html lang="ru"><head><meta charset="utf-8"><title>ChakraCore '+HostArchitecture+
    '</title><style>body{font:16px Arial,sans-serif;max-width:1100px;margin:28px auto;padding:0 18px;color:#20262c}'+
    'table{border-collapse:collapse;width:100%}td,th{border:1px solid #cbd1d8;padding:8px;text-align:left}'+
    'pre{white-space:pre-wrap;word-wrap:break-word;background:#f3f5f7;padding:12px}'+
    '.case{border-top:1px solid #cad0d6;margin-top:20px;padding-top:10px}.PASS{color:#14683b}'+
    '.FAIL,.ERROR,.TIMEOUT{color:#a32928}.UNSUPPORTED,.HOST_UNAVAILABLE{color:#80530c}'+
    '.detail{display:none}button,input,select{font:inherit;padding:6px}h2{font-size:20px}</style></head><body>'+
    '<h1>ChakraCore Delphi Lab '+HostArchitecture+'</h1><p>177 независимых сценариев в полном наборе. Это функциональные проверки, не сертификация ECMAScript.</p>'+
    '<p><b>'+Html(Stats)+'</b></p><p>PASS в тестах границ хоста подтверждает отсутствие API. UNSUPPORTED сохраняет конкретную ошибку и не означает сбой всего запуска.</p>'+
    '<p>Время обычного теста включает разбор, выполнение и обработку Promise, но не запуск worker. Время watchdog включает запуск процесса. Значения не являются чистым сравнением скорости Win32 и Win64.</p>'+
    '<pre>'+Html(Metadata)+'</pre><p><input id="query" onkeyup="filterTests()" placeholder="Поиск по ID, группе или названию"> '+
    '<select id="status" onchange="filterTests()"><option value="">Все статусы</option>';
  for K:=0 to High(States) do H:=H+'<option>'+States[K]+'</option>';
  H:=H+'</select> <button onclick="expandAll()">Показать весь код</button></p>';
  if Fatal<>'' then H:=H+'<h2 class="ERROR">Запуск заблокирован</h2><pre>'+Html(Fatal)+'</pre>';
  for I:=0 to High(Results) do
  begin
    R:=Results[I];Code:=R.Source;
    if Code='' then Code:=LoadUtf8(Root+'\tests\'+R.Test.FileName);
    Item:='{"id":'+Json(R.Test.Id)+',"group":'+Json(R.Test.Group)+',"title":'+Json(R.Test.Title)+
      ',"tier":'+Json(R.Test.Tier)+',"mode":'+Json(R.Test.Mode)+',"status":'+Json(R.Status)+
      ',"expected":'+Json(R.Test.Expected)+',"actual":'+Json(R.Actual)+
      ',"elapsed_ms":'+DecimalText(R.Milliseconds)+',"promise_jobs":'+IntToStr(R.Jobs)+
      ',"api_code":'+IntToStr(R.ApiCode)+',"error_name":'+Json(R.ErrorName)+
      ',"message":'+Json(R.MessageText)+',"line":'+IntToStr(R.Line)+',"line_in_wrapper":'+IntToStr(R.GeneratedLine)+',"column":'+IntToStr(R.Column)+
      ',"source_url":'+Json(R.Url)+',"source_line":'+Json(R.SourceLine)+',"stack":'+Json(R.Stack)+
      ',"explanation":'+Json(R.Test.Explanation)+',"source":'+Json(Code)+'}';
    if I>0 then J:=J+','+#10;J:=J+Item;
    T:=T+R.Test.Id+' ['+R.Status+'] '+R.Test.Title+#13#10+'Group: '+R.Test.Group+#13#10+
      'Mode: '+R.Test.Mode+'; tier: '+R.Test.Tier+#13#10+'Expected: '+R.Test.Expected+#13#10+
      'Actual: '+R.Actual+#13#10+'Execution ms: '+DecimalText(R.Milliseconds)+'; Promise jobs: '+IntToStr(R.Jobs)+#13#10+
      'Explanation: '+R.Test.Explanation+#13#10+'Error: '+R.ErrorName+'; '+R.MessageText+#13#10+
      'JSRT: 0x'+IntToHex(R.ApiCode,8)+'; '+R.Url+' ('+IntToStr(R.Line)+','+IntToStr(R.Column)+')'+#13#10+
      R.Stack+#13#10+'Source:'+#13#10+Code+#13#10;
    C:=C+Csv(R.Test.Id)+';'+Csv(R.Test.Group)+';'+Csv(R.Test.Tier)+';'+Csv(R.Test.Mode)+';'+Csv(R.Status)+';'+
      Csv(R.Test.Expected)+';'+Csv(R.Actual)+';'+DecimalText(R.Milliseconds)+';'+IntToStr(R.Jobs)+';'+
      Csv(R.ErrorName)+';'+IntToStr(R.ApiCode)+';'+IntToStr(R.Line)+';'+IntToStr(R.Column)+';'+Csv(R.MessageText)+';'+Csv(R.Url)+#13#10;
    H:=H+'<div class="case" data-status="'+Html(R.Status)+'"><h2 class="'+Html(R.Status)+'">'+Html(R.Test.Id+' ['+R.Status+'] '+R.Test.Title)+
      '</h2><p>'+Html(R.Test.Group+' | '+R.Test.Tier+' | '+R.Test.Mode)+'</p><p>'+Html(R.Test.Explanation)+'</p>'+
      '<table><tr><th>Ожидалось</th><th>Получено</th><th>Время мс</th><th>Promise jobs</th></tr><tr><td>'+Html(R.Test.Expected)+
      '</td><td>'+Html(R.Actual)+'</td><td>'+DecimalText(R.Milliseconds)+'</td><td>'+IntToStr(R.Jobs)+'</td></tr></table>'+
      '<p>'+Html(R.ErrorName+' '+R.MessageText)+'</p><button onclick="toggle(''d'+IntToStr(I)+''')">Код и подробности</button>'+
      '<div class="detail" id="d'+IntToStr(I)+'"><p>'+Html('JSRT 0x'+IntToHex(R.ApiCode,8)+'; '+R.Url+'; line='+IntToStr(R.Line)+'; column='+IntToStr(R.Column))+
      '</p><pre>'+Html(Code)+'</pre><pre>'+Html(R.SourceLine+#10+R.Stack)+'</pre></div></div>';
  end;
  J:=J+#10+']}';
  H:=H+'<script>function toggle(id){var e=document.getElementById(id);e.style.display=e.style.display==="block"?"none":"block";}'+
    'function filterTests(){var q=document.getElementById("query").value.toLowerCase(),s=document.getElementById("status").value,a=document.getElementsByTagName("div");'+
    'for(var i=0;i<a.length;i++){if(a[i].className==="case"){var t=(a[i].textContent||a[i].innerText||"").toLowerCase();a[i].style.display=(!q||t.indexOf(q)>=0)&&(!s||a[i].getAttribute("data-status")===s)?"block":"none";}}}'+
    'function expandAll(){var a=document.getElementsByTagName("div");for(var i=0;i<a.length;i++){if(a[i].className==="detail")a[i].style.display="block";}}</script></body></html>';
  SaveUtf8(Folder+'\report.json',J,False);SaveUtf8(Folder+'\report.html',H,False);
  SaveUtf8(Folder+'\report.txt',T);SaveUtf8(Folder+'\report.csv',C);
  SaveUtf8(Folder+'\summary.txt',Stats+#13#10);
end;

procedure RunLab;
var Root,DllPath,Folder,GroupFilter,CaseFilter,Fatal,Text:UnicodeString;
  Tests:TTestDefs;Results:TResults;Engine:TChakraEngine;I,N,Selected:Integer;
  Pause,ListOnly:Boolean;
begin
  if SameText(ParamStr(1),'/worker') then
  begin
    if ParamCount<>5 then raise Exception.Create('Invalid worker arguments');
    Worker(ParamStr(2),StrToInt(ParamStr(3)),ParamStr(4),ParamStr(5));Exit;
  end;
  Root:=FindRoot;LoadManifest(Root,Tests);
  GroupFilter:='';CaseFilter:='';Pause:=True;ListOnly:=False;I:=1;
  DllPath:=Root+'\runtime\'+HostArchitecture+'\ChakraCore.dll';
  while I<=ParamCount do
  begin
    Text:=ParamStr(I);
    if SameText(Text,'/no-pause') then Pause:=False
    else if SameText(Text,'/list') then ListOnly:=True
    else if SameText(Text,'/group') or SameText(Text,'/case') or SameText(Text,'/dll') then
    begin
      Inc(I);if I>ParamCount then raise Exception.Create('Missing argument for '+Text);
      if SameText(Text,'/group') then GroupFilter:=ParamStr(I)
      else if SameText(Text,'/case') then CaseFilter:=ParamStr(I)
      else DllPath:=ExpandFileName(ParamStr(I));
    end
    else if SameText(Text,'/help') or SameText(Text,'/?') then
    begin
      ConsoleLine('ChakraLab [/no-pause] [/list] [/case ID] [/group text] [/dll full-path]');Exit;
    end
    else raise Exception.Create('Unknown option '+Text);
    Inc(I);
  end;
  ConsoleLine('ChakraCore Delphi Lab 2.0 | '+HostArchitecture+' | '+IntToStr(Length(Tests))+' cases');
  if ListOnly then
  begin
    for I:=0 to High(Tests) do ConsoleLine(Tests[I].Id+' | '+Tests[I].Group+' | '+Tests[I].Title);
    Exit;
  end;
  Selected:=0;
  for I:=0 to High(Tests) do
    if ((CaseFilter='') or SameText(CaseFilter,Tests[I].Id)) and
      ((GroupFilter='') or (Pos(UpperCase(GroupFilter),UpperCase(Tests[I].Group))>0)) then Inc(Selected);
  if Selected=0 then raise Exception.Create('No tests match the filter');
  Folder:=Root+'\results\'+FormatDateTime('yyyymmdd_hhnnss_zzz',Now)+'_'+HostArchitecture;
  N:=0;while DirectoryExists(Folder) do begin Inc(N);Folder:=Folder+'_'+IntToStr(N);end;
  ForceDirectories(Folder);Fatal:='';Engine:=nil;
  try
    try
      Engine:=TChakraEngine.Create(DllPath);
      if not Engine.Run('JSON.stringify(6*7);','preflight.js',Text) or (Text<>'42') then
        raise Exception.Create('Preflight JSRT execution failed');
    except on E:Exception do Fatal:=E.ClassName+': '+E.Message;end;
  finally Engine.Free;end;
  SetLength(Results,0);
  if Fatal='' then
    for I:=0 to High(Tests) do
    begin
      if (CaseFilter<>'') and not SameText(CaseFilter,Tests[I].Id) then Continue;
      if (GroupFilter<>'') and (Pos(UpperCase(GroupFilter),UpperCase(Tests[I].Group))=0) then Continue;
      N:=Length(Results);SetLength(Results,N+1);Results[N].Test:=Tests[I];
      try RunChild(Root,DllPath,Folder,I,Results[N]);
      except on E:Exception do begin Results[N].Status:='ERROR';Results[N].MessageText:=E.Message;end;end;
      ConsoleLine(IntToStr(N+1)+'/'+IntToStr(Selected)+' '+Tests[I].Id+' ['+Results[N].Status+'] '+Tests[I].Title);
    end;
  WriteReports(Root,Folder,DllPath,Fatal,Results);
  ConsoleLine('Reports: '+Folder);
  ConsoleLine('PASS='+IntToStr(CountStatus(Results,'PASS'))+' UNSUPPORTED='+IntToStr(CountStatus(Results,'UNSUPPORTED'))+
    ' FAIL='+IntToStr(CountStatus(Results,'FAIL'))+' ERROR='+IntToStr(CountStatus(Results,'ERROR'))+
    ' TIMEOUT='+IntToStr(CountStatus(Results,'TIMEOUT')));
  ExitCode:=0;
  if Fatal<>'' then begin ConsoleLine('BLOCKED: '+Fatal);ExitCode:=2;end
  else if (CountStatus(Results,'FAIL')+CountStatus(Results,'ERROR')+CountStatus(Results,'TIMEOUT')+
    CountStatus(Results,'HOST_UNAVAILABLE'))>0 then ExitCode:=1;
  if Pause then begin ConsoleLine('Press Enter to exit...');Readln;end;
end;

end.
