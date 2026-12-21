// X018 Promise.allSettled
// Выявляет поддержку allSettled.
if(!(typeof Promise==="function" && typeof Set==="function" && typeof Promise.all==="function" && typeof Promise.allSettled==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
Promise.allSettled([Promise.resolve(2),Promise.reject("x")]).then(function(x){__labActual=x;});
