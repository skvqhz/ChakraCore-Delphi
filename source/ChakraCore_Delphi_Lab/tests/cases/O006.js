// O006 Getter и setter
// Вызов аксессоров свойства.
var o={_n:0,get n(){return this._n;},set n(v){this._n=v*2;}};o.n=3;return o.n;
