// F003 Rest параметры
// Проверяются пустой и непустой списки аргументов.
function sum(...xs){return xs.reduce(function(a,b){return a+b;},0);} return [sum(),sum(1,2,3)];
