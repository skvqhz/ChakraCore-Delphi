// I006 Пользовательский итератор
// Проверяется ручная реализация iterator protocol.
if(!(typeof Symbol==="function" && typeof Array.from==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
var o={[Symbol.iterator]:function(){var n=0;return {next:function(){return n<3?{value:++n,done:false}:{done:true};}};}};return Array.from(o);
