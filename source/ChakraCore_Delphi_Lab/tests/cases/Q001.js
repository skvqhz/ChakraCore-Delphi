// Q001 Promise.resolve и then
// Delphi регистрирует callback и выполняет очередь продолжений.
if(!(typeof Promise==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
Promise.resolve(21).then(function(x){__labActual=x*2;});
