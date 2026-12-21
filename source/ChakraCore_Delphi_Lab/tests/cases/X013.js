// X013 Object.fromEntries
// Обратное преобразование записей в объект.
if(!(typeof Object.fromEntries==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
return Object.fromEntries([["a",1],["b",2]]);
