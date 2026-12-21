// P003 Символьные ключи доступны рефлексии
// Symbol не делает поле секретным.
if(!(typeof Symbol==="function" && typeof Object.getOwnPropertySymbols==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
var k=Symbol("s");var o={title:"a"};o[k]=99;return [Object.keys(o).length,Object.getOwnPropertySymbols(o).length,o[k]];
