// F002 Значение параметра по умолчанию
// Проверяются отсутствие аргумента, undefined, null и явное число.
function f(x=7){return x;} return [f(),f(undefined),f(null),f(3)];
