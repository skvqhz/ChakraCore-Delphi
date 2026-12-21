// L008 Замыкания в цикле var
// Контрольный пример отличает var от let.
var f=[]; for(var i=0;i<3;i++){f.push(function(){return i;});} return f.map(function(x){return x();});
