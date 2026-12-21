// I001 Генератор выдаёт значения
// Проверяется последовательность через протокол итерации.
if(!(typeof Array.from==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
function* g(){yield 101;yield 102;yield 103;}return Array.from(g());
