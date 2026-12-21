// H003 Проверка типов в native callback
// Delphi создаёт TypeError через JSRT; исключение не пересекает C ABI.
return hostAdd("x",1);
