// S005 repeat
// Повторение строки.
if(!(typeof String.prototype.repeat==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
return "ab".repeat(3);
