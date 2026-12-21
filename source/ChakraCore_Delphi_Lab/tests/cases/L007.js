// L007 Замыкания в цикле let
// Каждая итерация let имеет собственную привязку.
var f=[]; for(let i=0;i<3;i++){f.push(function(){return i;});} return f.map(function(x){return x();});
