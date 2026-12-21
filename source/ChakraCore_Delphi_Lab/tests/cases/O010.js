// O010 Установка прототипа
// Отдельная проверка Object.setPrototypeOf.
if(!(typeof Object.setPrototypeOf==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
var o={};Object.setPrototypeOf(o,{x:9});return o.x;
