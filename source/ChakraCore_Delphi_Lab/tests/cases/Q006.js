// Q006 Promise.race
// Победитель определяется очередью готовых продолжений.
if(!(typeof Promise==="function" && typeof Promise.race==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
Promise.race([Promise.resolve("first"),Promise.resolve("second")]).then(function(x){__labActual=x;});
