// M009 WeakSet
// Добавление и удаление объекта.
if(!(typeof Set==="function" && typeof WeakSet==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
var k={};var s=new WeakSet([k]);return [s.has(k),s.delete(k),s.has(k)];
