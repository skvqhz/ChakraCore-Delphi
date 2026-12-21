// X002 Array.includes и NaN
// Отличается от indexOf по обработке NaN.
if(!(typeof Array.prototype.includes==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
return [1,NaN].includes(NaN);
