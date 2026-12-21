// A006 Array.from с преобразованием
// Преобразование array-like и map callback.
if(!(typeof Array.from==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
return Array.from({0:2,1:4,length:2},x=>x*3);
