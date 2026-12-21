// T005 subarray разделяет память
// Изменение view отражается в исходном массиве.
if(!(typeof Uint8Array==="function" && typeof Array.from==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
var a=new Uint8Array([1,2,3]);var b=a.subarray(1);b[0]=8;return Array.from(a);
