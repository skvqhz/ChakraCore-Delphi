// Q005 Promise.all порядок
// Результат сохраняет порядок входов.
if(!(typeof Promise==="function" && typeof Promise.all==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
Promise.all([Promise.resolve(3),Promise.resolve(1)]).then(function(x){__labActual=x;});
