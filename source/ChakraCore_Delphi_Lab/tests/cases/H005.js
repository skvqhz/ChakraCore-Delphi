// H005 Сборщик мусора и повторное выполнение
// После выполнения Delphi вызывает JsCollectGarbage и запускает контроль 6*7.
var a=[];for(var i=0;i<5000;i++)a.push({i:i});a=null;return 42;
