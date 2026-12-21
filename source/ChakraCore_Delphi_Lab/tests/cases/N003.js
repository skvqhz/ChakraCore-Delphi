// N003 Безопасные целые
// Граница точного представления целых Number.
if(!(typeof Number.isSafeInteger==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
return [Number.MAX_SAFE_INTEGER,Number.isSafeInteger(9007199254740991),Number.isSafeInteger(9007199254740992)];
