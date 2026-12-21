// P005 Строгий валидатор hp
// Исправляет пропуск NaN и Infinity из исходного примера.
if(!(typeof Proxy==="function" && typeof Number.isFinite==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
var p=new Proxy({hp:100},{set(t,k,v){if(k==="hp"&&(!Number.isFinite(v)||v<0))throw new RangeError("invalid hp");t[k]=v;return true;}});var rejected=0;[-1,NaN,Infinity,"5"].forEach(function(v){try{p.hp=v;}catch(e){if(e instanceof RangeError)rejected++;}});p.hp=75;return [rejected,p.hp];
