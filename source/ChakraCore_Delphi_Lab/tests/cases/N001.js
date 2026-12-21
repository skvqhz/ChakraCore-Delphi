// N001 Number.isFinite без приведения
// Строгое различение числа и строки.
if(!(typeof Number.isFinite==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
return [Number.isFinite(3),Number.isFinite("3"),Number.isFinite(NaN),Number.isFinite(Infinity)];
