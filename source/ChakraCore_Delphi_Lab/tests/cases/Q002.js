// Q002 Синхронный код раньше then
// Проверяется последовательность, а не только наличие Promise.
if(!(typeof Promise==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
var log=["start"];Promise.resolve().then(function(){log.push("then");__labActual=log;});log.push("end");
