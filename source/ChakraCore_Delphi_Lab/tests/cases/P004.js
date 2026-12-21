// P004 Ловушка get
// Перехват чтения свойства.
if(!(typeof Proxy==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
var p=new Proxy({x:4},{get(t,k){return k==="x"?t[k]*2:t[k];}});return p.x;
