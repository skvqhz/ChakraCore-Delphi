// F008 bind call и apply
// Проверяется передача this и аргументов.
function f(a,b){return this.n+a+b;} return [f.call({n:1},2,3),f.apply({n:2},[3,4]),f.bind({n:3},4)(5)];
