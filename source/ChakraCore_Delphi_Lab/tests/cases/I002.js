// I002 Завершение генератора
// Проверяется done, return и повторный next после завершения.
function* g(){yield 1;return 9;}var x=g();return [x.next(),x.next(),x.next()];
