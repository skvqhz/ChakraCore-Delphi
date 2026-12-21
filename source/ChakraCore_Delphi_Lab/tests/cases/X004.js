// X004 padStart и padEnd
// Заполнение строк до нужной длины.
if(!(typeof String.prototype.padEnd==="function" && typeof String.prototype.padStart==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
return ["7".padStart(3,"0"),"x".padEnd(3,".")];
