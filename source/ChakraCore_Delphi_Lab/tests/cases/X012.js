// X012 Array.flat
// Проверка метода flat.
if(!(typeof Array.prototype.flat==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
return [1,[2,[3]]].flat(2);
