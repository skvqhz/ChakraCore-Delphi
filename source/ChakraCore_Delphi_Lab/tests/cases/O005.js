// O005 Object.is
// Отличия Object.is от ===.
if(!(typeof Object.is==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
return [Object.is(NaN,NaN),Object.is(0,-0),NaN===NaN,0===-0];
