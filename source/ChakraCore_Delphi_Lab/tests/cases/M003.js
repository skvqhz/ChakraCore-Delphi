// M003 Ключи Map являются объектами
// Разные объекты не сливаются в один ключ.
if(!(typeof Map==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
var a={},b={};var m=new Map([[a,1],[b,2]]);return [m.size,m.get(a),m.get(b)];
