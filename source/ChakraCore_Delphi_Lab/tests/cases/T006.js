// T006 slice копирует память
// Копия не меняет исходный буфер.
if(!(typeof Uint8Array==="function" && typeof Array.from==="function" && typeof Uint8Array.prototype.slice==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
var a=new Uint8Array([1,2,3]);var b=a.slice(1);b[0]=8;return Array.from(a);
