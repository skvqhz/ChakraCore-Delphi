// M007 WeakMap
// Функциональность WeakMap; сборка мусора не оценивается.
if(!(typeof Map==="function" && typeof WeakMap==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
var k={};var w=new WeakMap();w.set(k,9);return [w.get(k),w.has(k),typeof w.size];
