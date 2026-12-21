// A001 Полная цепочка filter map reduce
// Проверяются промежуточный массив, сумма и неизменность исходного.
var src=[1,2,3,4,5,6]; var out=src.filter(function(x){return x%2===0;}).map(function(x){return x*x;});return [out,out.reduce(function(a,b){return a+b;},0),src];
