// T001 Uint8Array чтение и запись
// Полная проверка всех элементов.
if(!(typeof Uint8Array==="function" && typeof Array.from==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
var a=new Uint8Array([10,20,30]);a[1]+=5;return [a instanceof Uint8Array,a.length,Array.from(a)];
