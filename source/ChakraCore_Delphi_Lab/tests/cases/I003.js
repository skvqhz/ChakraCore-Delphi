// I003 Передача в next
// Аргумент next становится результатом yield.
function* g(){var x=yield 1;yield x*2;}var a=g();a.next();return a.next(7).value;
