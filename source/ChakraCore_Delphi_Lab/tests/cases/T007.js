// T007 DataView за границей
// Выход за диапазон обрабатывается исключением.
if(!(typeof ArrayBuffer==="function" && typeof DataView==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
return new DataView(new ArrayBuffer(2)).getUint32(0);
