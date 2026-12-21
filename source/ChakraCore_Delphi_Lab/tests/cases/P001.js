// P001 Уникальные Symbol
// Одинаковое описание не делает символы одинаковыми.
if(!(typeof Symbol==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
return Symbol("x")===Symbol("x");
