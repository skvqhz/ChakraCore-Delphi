// S004 startsWith endsWith includes
// Наличие и работа методов поиска.
if(!(typeof String.prototype.endsWith==="function" && typeof String.prototype.includes==="function" && typeof String.prototype.startsWith==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
return ["abcdef".startsWith("ab"),"abcdef".endsWith("ef"),"abcdef".includes("cd")];
