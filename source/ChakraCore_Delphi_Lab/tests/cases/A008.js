// A008 fill и copyWithin
// Проверяются изменения элементов и границы диапазона.
if(!(typeof Array.prototype.copyWithin==="function" && typeof Array.prototype.fill==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
var a=[1,2,3,4];a.copyWithin(1,2);return [a,[0,0,0].fill(7,1)];
