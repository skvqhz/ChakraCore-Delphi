// P008 Reflect.ownKeys
// Возвращаются строковые и символьные ключи.
if(!(typeof Reflect==="object" && typeof Symbol==="function" && typeof Reflect.ownKeys==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
var s=Symbol("s"),o={x:1};o[s]=2;return [Reflect.ownKeys(o).length,typeof Reflect.ownKeys(o)[1]];
