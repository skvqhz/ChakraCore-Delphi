// LOAD03 JSON десяти тысяч объектов
// Проверяется целостность после сериализации.
var a=[];for(var i=0;i<10000;i++)a.push({id:i,n:"item"+i});var b=JSON.parse(JSON.stringify(a));return [b.length,b[9999].id,b[9999].n];
