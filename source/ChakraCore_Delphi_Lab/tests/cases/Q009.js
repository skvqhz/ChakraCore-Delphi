// Q009 Исключение внутри async
// Ошибка async функции становится rejected Promise.
async function f(){throw new TypeError("async error");}f().catch(function(e){__labActual=[e.name,e.message];});
