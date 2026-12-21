// X014 Именованные группы RegExp
// Проверка синтаксиса named capture groups.
return /(?<word>[a-z]+)/.exec("abc").groups.word;
