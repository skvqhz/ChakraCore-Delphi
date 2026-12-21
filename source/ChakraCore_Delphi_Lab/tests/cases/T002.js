// T002 Преобразование Uint8Array
// Переполнение, отрицательное значение и дробная часть.
if(!(typeof Uint8Array==="function" && typeof Array.from==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
return Array.from(new Uint8Array([256,-1,1.9]));
