// M006 NaN и нули в Set
// Коллекция использует SameValueZero.
if(!(typeof Set==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
var s=new Set([NaN,NaN,0,-0]);return [s.size,s.has(NaN)];
