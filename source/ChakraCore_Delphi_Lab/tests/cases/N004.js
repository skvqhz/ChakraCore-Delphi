// N004 Math.trunc sign imul
// Проверка расширений Math.
if(!(typeof Math.imul==="function" && typeof Math.sign==="function" && typeof Math.trunc==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
return [Math.trunc(-2.9),Math.sign(-3),Math.imul(0xFFFFFFFF,5)];
