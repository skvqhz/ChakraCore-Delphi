// N002 Number.isInteger
// Целое число и пограничные значения.
if(!(typeof Number.isInteger==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
return [Number.isInteger(3),Number.isInteger(3.5),Number.isInteger(Infinity)];
