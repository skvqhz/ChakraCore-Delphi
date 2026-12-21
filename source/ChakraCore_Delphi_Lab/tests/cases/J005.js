// J005 undefined в JSON
// Поля объекта и элементы массива обрабатываются по-разному.
return [JSON.stringify({x:undefined,y:1}),JSON.stringify([undefined,1])];
