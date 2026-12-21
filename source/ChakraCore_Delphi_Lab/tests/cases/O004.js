// O004 Object.assign
// Поздний источник заменяет совпадающее поле.
if(!(typeof Object.assign==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
return Object.assign({a:1},{b:2},{a:3});
