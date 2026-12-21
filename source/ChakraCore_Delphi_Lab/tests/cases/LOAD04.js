// LOAD04 Десять тысяч записей Map
// Небольшая функциональная нагрузка на Map.
if(!(typeof Map==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
var m=new Map();for(var i=0;i<10000;i++)m.set(i,i*2);return [m.size,m.get(9999)];
