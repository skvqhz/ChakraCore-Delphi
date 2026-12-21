// A007 Array.of
// Один аргумент имеет разный смысл у Array.of и Array.
if(!(typeof Array.of==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
return [Array.of(3),new Array(3).length];
