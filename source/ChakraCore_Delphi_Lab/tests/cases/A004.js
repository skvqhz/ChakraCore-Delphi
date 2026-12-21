// A004 Пропуски в массиве
// map не вызывает callback для отсутствующих элементов.
var a=[]; a[2]=3; var calls=0; a.map(function(x){calls++;return x;}); return [a.length,calls,0 in a,2 in a];
