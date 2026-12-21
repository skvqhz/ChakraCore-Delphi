// A005 find и findIndex
// Поиск значения и индекса.
if(!(typeof Array.prototype.find==="function" && typeof Array.prototype.findIndex==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
var a=[2,5,8];return [a.find(x=>x>4),a.findIndex(x=>x>4)];
