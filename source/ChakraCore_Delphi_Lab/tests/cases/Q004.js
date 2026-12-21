// Q004 Promise rejection и catch
// Отклонение обрабатывается внутри JavaScript.
if(!(typeof Promise==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
Promise.reject(new Error("expected")).catch(function(e){__labActual=e.message;});
