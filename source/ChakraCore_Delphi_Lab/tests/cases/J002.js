// J002 Unicode и экранирование JSON
// Переносы, кавычки и обратный слеш не теряются.
var s="Привет\n\"x\"\\end";return JSON.parse(JSON.stringify(s))===s;
