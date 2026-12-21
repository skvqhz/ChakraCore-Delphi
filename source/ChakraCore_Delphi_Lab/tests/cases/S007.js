// S007 Суррогатная пара
// Длина в UTF16 и кодовая точка имеют разные смыслы.
if(!(typeof String.fromCodePoint==="function" && typeof String.prototype.codePointAt==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
var s="🚀"; return [s.length,s.codePointAt(0),String.fromCodePoint(0x1F680)===s];
