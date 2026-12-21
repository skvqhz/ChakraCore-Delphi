// T003 Общий ArrayBuffer
// Представления видят один и тот же буфер.
if(!(typeof ArrayBuffer==="function" && typeof Uint8Array==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
var b=new ArrayBuffer(4);var a=new Uint8Array(b);var c=new Uint8Array(b);a[0]=9;return [c[0],b.byteLength];
