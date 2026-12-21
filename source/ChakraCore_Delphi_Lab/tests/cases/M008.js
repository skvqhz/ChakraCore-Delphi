// M008 WeakMap отвергает числовой ключ
// Обычное число не является допустимым слабым ключом.
if(!(typeof Map==="function" && typeof WeakMap==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
var w=new WeakMap();w.set(1,2);
