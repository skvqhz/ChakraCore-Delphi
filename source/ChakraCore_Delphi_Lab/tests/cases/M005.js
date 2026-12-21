// M005 Уникальность Set
// Повтор устраняется, порядок сохраняется.
if(!(typeof Set==="function" && typeof Array.from==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
var s=new Set(["fire","ice","fire"]);return [s.size,Array.from(s)];
