// B010 Строгий режим и глобальная переменная
// Необъявленное присваивание запрещено в strict mode.
"use strict"; try { undeclaredLabVariable=1; } catch(e){ return e.name; } return "no error";
