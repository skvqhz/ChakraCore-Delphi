// ENV10 import нельзя запускать как обычный script
// В этом хосте нет загрузчика модулей. Проверяется classic-script режим JSRT.
import x from "missing-module.js";return x;
