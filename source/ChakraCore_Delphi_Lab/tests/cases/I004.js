// I004 Делегирование yield star
// yield* делегирует обход другому iterable.
if(!(typeof Array.from==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
function* g(){yield* [1,2];yield 3;}return Array.from(g());
