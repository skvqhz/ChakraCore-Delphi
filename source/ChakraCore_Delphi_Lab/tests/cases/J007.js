// J007 Функция reviver
// Преобразование значения при восстановлении.
return JSON.parse("{\"n\":3}",function(k,v){return k==="n"?v*2:v;}).n;
