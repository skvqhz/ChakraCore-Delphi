// I008 return генератора
// Выполнение finally при досрочном завершении.
function* g(){try{yield 1;}finally{yield 2;}}var a=g();a.next();return [a.return(9),a.next()];
