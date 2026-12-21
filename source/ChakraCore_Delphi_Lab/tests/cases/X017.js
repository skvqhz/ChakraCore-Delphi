// X017 Наличие WebAssembly
// Проверка поверхности API; выполнение wasm не утверждается.
if(!(typeof WebAssembly==="object" && typeof WebAssembly.Module==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
return typeof WebAssembly==="object" && typeof WebAssembly.Module==="function";
