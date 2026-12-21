// T008 Float64Array
// Размер элемента не зависит от Win32 или Win64.
if(!(typeof Float64Array==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
var a=new Float64Array([1.5,2.25]);return [a.BYTES_PER_ELEMENT,a[0]+a[1]];
