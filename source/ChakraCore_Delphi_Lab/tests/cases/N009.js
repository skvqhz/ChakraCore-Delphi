// N009 Sticky RegExp
// Поиск начинается строго с lastIndex.
var r=/a/y;r.lastIndex=1;return [r.exec("ba")[0],r.lastIndex];
