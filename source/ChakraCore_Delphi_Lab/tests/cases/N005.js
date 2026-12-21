// N005 Date UTC
// Тест не зависит от часового пояса виртуальной машины.
var d=new Date(Date.UTC(2020,0,2,3,4,5));return [d.getUTCFullYear(),d.getUTCMonth(),d.getUTCDate(),d.toISOString()];
