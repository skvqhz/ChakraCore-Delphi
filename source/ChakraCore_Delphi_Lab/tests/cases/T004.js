// T004 DataView порядок байтов
// Проверяется явно заданный big-endian.
if(!(typeof ArrayBuffer==="function" && typeof DataView==="function" && typeof Uint8Array==="function" && typeof Array.from==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
var b=new ArrayBuffer(2),v=new DataView(b);v.setUint16(0,0x1234,false);return Array.from(new Uint8Array(b));
