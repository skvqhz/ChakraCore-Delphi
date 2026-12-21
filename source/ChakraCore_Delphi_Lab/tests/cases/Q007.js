// Q007 Тогдаемый объект
// Обработка thenable через Promise.resolve.
if(!(typeof Promise==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
Promise.resolve({then:function(resolve){resolve(8);}}).then(function(x){__labActual=x;});
