// M001 Изменение Map
// Запись, обновление и размер.
if(!(typeof Map==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
var m=new Map();m.set("potion",2).set("key",1);m.set("potion",3);return [m.get("potion"),m.size,m.has("key")];
