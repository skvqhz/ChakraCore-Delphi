// P009 Reflect.apply
// Вызов функции с заданным this.
if(!(typeof Reflect==="object" && typeof Reflect.apply==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
return Reflect.apply(function(a,b){return this.n+a+b;},{n:1},[2,3]);
