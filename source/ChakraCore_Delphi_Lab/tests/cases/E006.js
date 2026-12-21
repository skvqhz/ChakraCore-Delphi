// E006 Выполнение finally
// Порядок try, catch и finally.
var a=[];try{a.push(1);throw new Error("x");}catch(e){a.push(2);}finally{a.push(3);}return a;
