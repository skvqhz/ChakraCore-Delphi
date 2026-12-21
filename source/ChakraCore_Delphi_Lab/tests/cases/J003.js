// J003 Некорректный JSON
// Парсер обязан отвергнуть повреждённый JSON.
return JSON.parse("{broken}");
