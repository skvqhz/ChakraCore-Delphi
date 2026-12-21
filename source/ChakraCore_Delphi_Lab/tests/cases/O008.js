// O008 Дескриптор свойства
// Не перечисляемое свойство сохраняет значение.
var o={};Object.defineProperty(o,"x",{value:7,enumerable:false});return [o.x,Object.keys(o).length];
