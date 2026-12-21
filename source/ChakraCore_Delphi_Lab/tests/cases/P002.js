// P002 Реестр Symbol.for
// Глобальный реестр и обратный поиск.
if(!(typeof Symbol==="function" && typeof Symbol.for==="function" && typeof Symbol.keyFor==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
return [Symbol.for("x")===Symbol.for("x"),Symbol.keyFor(Symbol.for("x"))];
