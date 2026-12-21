// E007 Ошибка пересекает границу функции
// Ошибка передаётся вызывающему коду.
function f(){throw new Error("inside");}try{f();}catch(e){return e.message;}
