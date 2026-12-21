// I007 Закрытие итератора при break
// for...of вызывает return при досрочном выходе.
if(!(typeof Symbol==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
var closed=false;var o={[Symbol.iterator]:function(){return {next:function(){return {value:1,done:false};},return:function(){closed=true;return {done:true};}};}};for(var x of o){break;}return closed;
