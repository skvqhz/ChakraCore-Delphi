// X016 Intl форматирование
// Результат зависит от конфигурации Intl в конкретной DLL.
if(!(typeof Intl==="object" && typeof Intl.NumberFormat==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
return new Intl.NumberFormat("en-US",{useGrouping:false,maximumFractionDigits:0}).format(1234);
