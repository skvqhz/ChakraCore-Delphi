// X003 Object.values и entries
// Проверка расширений Object.
if(!(typeof Object.entries==="function" && typeof Object.values==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
return [Object.values({a:1,b:2}),Object.entries({a:1,b:2})];
