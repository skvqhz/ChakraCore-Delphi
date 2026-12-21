// F005 Лексический this у стрелки
// В отличие от исходного примера проверяется захват this.
var o={n:9,f:function(){return (()=>this.n)();}};return o.f();
