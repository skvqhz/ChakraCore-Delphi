// O007 Запрет записи после freeze
// В строгом режиме изменение frozen свойства вызывает ошибку.
"use strict";var o=Object.freeze({x:1});o.x=2;
