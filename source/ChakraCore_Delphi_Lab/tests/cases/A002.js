// A002 reduce пустого массива с начальным значением
// Начальное значение возвращается без вызова callback.
return [].reduce(function(a,b){return a+b;},9);
