// M002 Порядок обхода Map
// Обход следует порядку вставки.
if(!(typeof Map==="function" && typeof Array.from==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
return Array.from(new Map([["b",2],["a",1]]).keys());
