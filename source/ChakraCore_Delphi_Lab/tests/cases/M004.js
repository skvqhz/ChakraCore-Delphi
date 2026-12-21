// M004 Удаление и clear
// Проверяются оба способа удаления.
if(!(typeof Map==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
var m=new Map([[1,2]]);var d=m.delete(1);m.set(2,3);m.clear();return [d,m.size];
