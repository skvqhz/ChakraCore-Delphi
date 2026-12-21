// P006 Ограничение исходного валидатора
// Контрольный тест показывает, почему исходное условие недостаточно.
var accepted=[];[NaN,Infinity].forEach(function(v){accepted.push(!(typeof v!=="number"||v<0));});return accepted;
