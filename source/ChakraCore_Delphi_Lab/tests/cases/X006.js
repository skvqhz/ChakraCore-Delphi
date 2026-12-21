// X006 Promise.finally
// Отдельная проверка finally без изменения разрешённого значения.
if(!(typeof Promise==="function" && typeof Promise.prototype.finally==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
Promise.resolve(7).finally(function(){}).then(function(x){__labActual=x;});
