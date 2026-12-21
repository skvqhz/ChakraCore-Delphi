// E001 Перехват TypeError
// Контроль вручную созданной ошибки.
try{throw new TypeError("demo");}catch(e){return [e.name,e.message,e instanceof TypeError];}
