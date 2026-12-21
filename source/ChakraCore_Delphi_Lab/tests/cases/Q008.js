// Q008 async и await
// Проверяются синтаксис async/await и обслуживание продолжений.
if(!(typeof Promise==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
async function f(){return (await Promise.resolve(5))+1;}f().then(function(x){__labActual=x;});
