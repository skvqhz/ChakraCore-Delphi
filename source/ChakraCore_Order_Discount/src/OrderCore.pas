unit OrderCore;
{$IFDEF FPC}{$mode delphiunicode}{$ENDIF}
interface
uses Windows, SysUtils, Classes, ChakraApi, LabSupport;
type
  TOrderResult = record
    Ok: Boolean;
    JsonText, Summary, Signature, ErrorName, ErrorMessage: UnicodeString;
  end;
  TOrderCalculator = class
  private
    FEngine: TChakraEngine;
  public
    constructor Create(const Root: UnicodeString);
    destructor Destroy; override;
    function Calculate(const Input, Rule, RuleUrl: UnicodeString): TOrderResult;
  end;
function FindRoot: UnicodeString;
function RulePath(const Root: UnicodeString): UnicodeString;
function RuntimePath(const Root: UnicodeString): UnicodeString;
function NewResultsFolder(const Root: UnicodeString): UnicodeString;

implementation
function FindRoot: UnicodeString;
var Path: UnicodeString; I: Integer;
begin
  Path := ExcludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0)));
  for I := 0 to 6 do
  begin
    if FileExists(Path+'\scripts\pricing.js') and FileExists(Path+'\tests\manifest.tsv') then
    begin Result := Path; Exit; end;
    Path := ExtractFileDir(Path);
  end;
  raise Exception.Create('Не найдена папка проекта. Распакуйте весь архив, включая scripts и tests.');
end;
function RulePath(const Root: UnicodeString): UnicodeString;
begin Result := Root+'\scripts\pricing.js'; end;
function RuntimePath(const Root: UnicodeString): UnicodeString;
begin Result := Root+'\runtime\'+HostArchitecture+'\ChakraCore.dll'; end;
function NewResultsFolder(const Root: UnicodeString): UnicodeString;
begin
  Result := Root+'\results\'+FormatDateTime('yyyymmdd_hhnnss_zzz',Now)+'_'+HostArchitecture+'_'+IntToStr(GetCurrentProcessId);
  if not ForceDirectories(Result) then raise Exception.Create('Не удалось создать '+Result);
end;
constructor TOrderCalculator.Create(const Root: UnicodeString);
begin inherited Create; FEngine := TChakraEngine.Create(RuntimePath(Root)); end;
destructor TOrderCalculator.Destroy;
begin FEngine.Free; inherited; end;
function TOrderCalculator.Calculate(const Input, Rule, RuleUrl: UnicodeString): TOrderResult;
var Script: UnicodeString;
begin
  Result.Ok := False; Result.JsonText := ''; Result.Summary := ''; Result.Signature := '';
  Result.ErrorName := ''; Result.ErrorMessage := '';
  FEngine.SetGlobalString('__orderInput', Input);
  FEngine.SetGlobalString('__orderSummary', '');
  FEngine.SetGlobalString('__orderSignature', '');
  Script := '(function(){"use strict";'+#10+Rule+#10+
    'if(typeof calculateOrder!=="function")throw new TypeError("Не найдена функция calculateOrder");'+#10+
    'var r=calculateOrder(JSON.parse(__orderInput));'+#10+
    'if(!r||typeof r!=="object")throw new TypeError("Правило должно вернуть объект результата");'+#10+
    'var a=[r.grossCents,r.discountPercent,r.discountCents,r.totalCents,r.linesCount,r.quantityTotal];'+#10+
    'for(var i=0;i<a.length;i++)if(typeof a[i]!=="number"||!isFinite(a[i])||Math.floor(a[i])!==a[i]||a[i]<0)throw new TypeError("Неверный формат результата");'+#10+
    'function money(n){return Math.floor(n/100)+","+("0"+(n%100)).slice(-2);}'+#10+
    '__orderSignature=JSON.stringify(a);'+#10+
    '__orderSummary="Заказ: "+r.orderId+"\r\nПокупатель: "+r.customer+"\r\nСумма: "+money(r.grossCents)+"\r\nСкидка: "+r.disc' +
      'ountPercent+"% ("+money(r.discountCents)+")\r\nК оплате: "+money(r.totalCents)+"\r\nПозиций: "+r.linesCount+"; товаров: ' +
      '"+r.quantityTotal;'+#10+
    'return JSON.stringify(r,null,2);})()';
  if not FEngine.Run(Script, RuleUrl, Result.JsonText) then
  begin Result.ErrorName := FEngine.Error.Name; Result.ErrorMessage := FEngine.Error.MessageText; Exit; end;
  if not FEngine.Run('__orderSignature', 'result-signature.js', Result.Signature) then
    raise Exception.Create('Не удалось прочитать результат');
  if not FEngine.Run('__orderSummary', 'result-summary.js', Result.Summary) then
    raise Exception.Create('Не удалось прочитать пояснение');
  Result.Ok := True;
end;
end.
