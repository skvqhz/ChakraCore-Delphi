// S008 Итерация Unicode строки
// Итератор строки объединяет суррогатную пару.
if(!(typeof Array.from==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
return Array.from("A🚀").length;
