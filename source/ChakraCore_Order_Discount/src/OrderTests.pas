unit OrderTests;
{$IFDEF FPC}{$mode delphiunicode}{$ENDIF}
interface
uses Windows, SysUtils, Classes, OrderCore, ChakraApi, LabSupport;
function RunSuite(const Root: UnicodeString; Lines: TStrings; out Folder: UnicodeString): Boolean;
implementation
function Csv(const S: UnicodeString): UnicodeString;
begin Result := '"'+StringReplace(S,'"','""',[rfReplaceAll])+'"'; end;
function RunSuite(const Root: UnicodeString; Lines: TStrings; out Folder: UnicodeString): Boolean;
var Calc:TOrderCalculator; Manifest,Fields:TStringList; I,Passed,Failed:Integer;
  Input,Rule,Mode,Id,Title,Expected,Actual,Name,Details,Status,JsonRows,CsvRows,HtmlRows,TextRows:UnicodeString;
  ExeBefore,ExeAfter,RuleBefore,RuleAfter,HotFile:UnicodeString;
  R,First:TOrderResult; Condition:Boolean;
begin
  Result:=False;
  Folder:=NewResultsFolder(Root); Lines.Clear;
  Manifest:=TStringList.Create; Fields:=TStringList.Create; Calc:=nil;
  Passed:=0; Failed:=0; JsonRows:=''; CsvRows:='id;title;status;expected;actual;error;details'+#13#10;
  HtmlRows:=''; TextRows:='';
  try
    SaveUtf8(Folder+'\manifest.tsv',LoadUtf8(Root+'\tests\manifest.tsv'));
    Manifest.Text:=LoadUtf8(Root+'\tests\manifest.tsv');
    Fields.StrictDelimiter:=True; Fields.Delimiter:=#9; Fields.QuoteChar:=#0;
    Calc:=TOrderCalculator.Create(Root);
    ExeBefore:=FileSha256(ParamStr(0));
    Lines.Add('ChakraCore: расчёт заказа | '+HostArchitecture+' | 30 проверок');
    Lines.Add('Один runtime и context используются на протяжении всего набора.');
    for I:=1 to Manifest.Count-1 do
    begin
      if Trim(Manifest[I])='' then Continue;
      Fields.DelimitedText:=Manifest[I];
      if Fields.Count<>7 then raise Exception.Create('Некорректная строка manifest.tsv: '+IntToStr(I+1));
      Id:=Fields[0]; Title:=Fields[1]; Mode:=Fields[6]; Expected:=Fields[5];
      Input:=LoadUtf8(Root+'\'+StringReplace(Fields[2],'/','\',[rfReplaceAll]));
      Rule:=LoadUtf8(Root+'\'+StringReplace(Fields[3],'/','\',[rfReplaceAll]));
      Condition:=True; Details:='';
      SaveUtf8(Folder+'\inputs\'+Id+'.json',Input);
      SaveUtf8(Folder+'\rules\'+Id+'.js',Rule);
      if Mode='recovery_runtime' then
      begin
        First:=Calc.Calculate(LoadUtf8(Root+'\data\order_invalid.json'),Rule,'recovery-invalid.js');
        Condition:=not First.Ok and (First.ErrorName='TypeError');
        Details:='Сначала TypeError, затем корректный расчёт; runtime/context не пересоздаётся.';
      end
      else if Mode='recovery_syntax' then
      begin
        First:=Calc.Calculate(Input,LoadUtf8(Root+'\scripts\broken.js'),'recovery-broken.js');
        Condition:=not First.Ok and (First.ErrorName='SyntaxError');
        Details:='Сначала SyntaxError, затем корректный расчёт; runtime/context не пересоздаётся.';
      end;
      if Mode='hot_reload' then
      begin
        HotFile:=Folder+'\hot_reload.js'; SaveUtf8(HotFile,Rule);
        RuleBefore:=FileSha256(HotFile);
        First:=Calc.Calculate(Input,LoadUtf8(HotFile),HotFile);
        SaveUtf8(Folder+'\hot_reload_before.json',First.JsonText);
        SaveUtf8(HotFile,LoadUtf8(Root+'\scripts\pricing_20.js'));
        RuleAfter:=FileSha256(HotFile);
        R:=Calc.Calculate(Input,LoadUtf8(HotFile),HotFile);
        ExeAfter:=FileSha256(ParamStr(0));
        Condition:=First.Ok and (First.Signature='[600000,10,60000,540000,1,2]') and
          (RuleBefore<>RuleAfter) and (ExeBefore=ExeAfter) and (Length(ExeBefore)=64);
        Details:='До: '+First.Signature+'; после: '+R.Signature+#13#10+
          'EXE SHA-256 до='+ExeBefore+#13#10+'EXE SHA-256 после='+ExeAfter+#13#10+
          'JS SHA-256 до='+RuleBefore+#13#10+'JS SHA-256 после='+RuleAfter;
        SaveUtf8(Folder+'\rules\'+Id+'_after.js',LoadUtf8(HotFile));
      end
      else R:=Calc.Calculate(Input,Rule,Fields[3]);
      Name:=R.ErrorName;
      if R.Ok then Actual:=R.Signature else Actual:=R.ErrorName;
      if Fields[4]='OK' then Condition:=Condition and R.Ok else Condition:=Condition and not R.Ok;
      Condition:=Condition and (Actual=Expected);
      if Id='D10' then Condition:=Condition and (Pos('Мария',R.JsonText)>0) and (Pos('\"Тест\"',R.JsonText)>0);
      if Condition then begin Status:='PASS'; Inc(Passed); end
      else begin Status:='FAIL'; Inc(Failed); end;
      SaveUtf8(Folder+'\outputs\'+Id+'.txt',R.Summary+#13#10+R.JsonText+#13#10+R.ErrorName+': '+R.ErrorMessage+#13#10+Details);
      Lines.Add(Id+' ['+Status+'] '+Title+' | '+Actual);
      TextRows:=TextRows+Id+' ['+Status+'] '+Title+#13#10+'Ожидалось: '+Expected+#13#10+
        'Получено: '+Actual+#13#10+R.ErrorMessage+#13#10+Details+#13#10+#13#10;
      CsvRows:=CsvRows+Csv(Id)+';'+Csv(Title)+';'+Csv(Status)+';'+Csv(Expected)+';'+Csv(Actual)+';'+Csv(R.ErrorMessage)+';'+Csv(Details)+#13#10;
      HtmlRows:=HtmlRows+'<tr><td>'+Html(Id)+'</td><td>'+Html(Title)+'</td><td>'+Status+'</td><td><code>'+Html(Expected)+'</code></td><td><code>'+Html(Actual)+'</code></td><td><pre>'+Html(R.ErrorMessage+#13#10+Details)+'</pre></td></tr>';
      if JsonRows<>'' then JsonRows:=JsonRows+',';
      JsonRows:=JsonRows+'{"id":'+Json(Id)+',"title":'+Json(Title)+',"status":'+Json(Status)+
        ',"expected":'+Json(Expected)+',"actual":'+Json(Actual)+',"error":'+Json(R.ErrorMessage)+',"details":'+Json(Details)+'}';
    end;
    Details:='architecture='+HostArchitecture+#13#10+'compiler='+CompilerDescription+#13#10+
      'os='+WindowsDescription+#13#10+'system='+SystemDescription+#13#10+
      'dll='+RuntimePath(Root)+#13#10+'dll_version='+FileVersion(RuntimePath(Root))+#13#10+
      'dll_sha256='+FileSha256(RuntimePath(Root))+#13#10+'exe_sha256='+ExeBefore+#13#10+
      'timestamp_local='+FormatDateTime('yyyy-mm-dd hh:nn:ss',Now)+#13#10+'same_context=true'+#13#10;
    Status:='PASS='+IntToStr(Passed)+' FAIL='+IntToStr(Failed);
    SaveUtf8(Folder+'\report.txt',Status+#13#10+Details+#13#10+TextRows);
    SaveUtf8(Folder+'\report.csv',CsvRows);
    SaveUtf8(Folder+'\report.json','{"architecture":'+Json(HostArchitecture)+',"passed":'+IntToStr(Passed)+
      ',"failed":'+IntToStr(Failed)+',"metadata":'+Json(Details)+',"tests":['+JsonRows+']}');
    SaveUtf8(Folder+'\report.html','<!doctype html><html lang="ru"><head><meta charset="utf-8"><title>Расчёт заказа — '+HostArchitecture+
      '</title><style>body{font:16px Arial;margin:28px;color:#111;background:white}table,th,td{background:white!important}table' +
      '{border-collapse:collapse;width:100%}th,td{border:1px solid #888;padding:8px;text-align:left;vertical-align:top}code,pre' +
      '{font-family:"Courier New",monospace}pre{white-space:pre-wrap;overflow-wrap:anywhere}h1{font-size:26px}</style></head><b' +
      'ody><h1>ChakraCore: расчёт заказа — '+HostArchitecture+
      '</h1><h2>'+Status+'</h2><pre>'+Html(Details)+'</pre><table><tr><th>ID</th><th>Проверка</th><th>Статус</th><th>Ожидалось</th><th>Получено</th><th>Подробности</th></tr>'+HtmlRows+'</table></body></html>');
    Lines.Add(''); Lines.Add(Status); Lines.Add('Результаты: '+Folder);
    Result:=Failed=0;
  finally Calc.Free; Fields.Free; Manifest.Free; end;
end;
end.
