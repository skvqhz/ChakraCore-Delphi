// Q003 Цепочка Promise
// Продолжения могут добавлять новые задачи в ту же очередь.
if(!(typeof Promise==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
Promise.resolve(2).then(function(x){return x+3;}).then(function(x){__labActual=x*4;});
