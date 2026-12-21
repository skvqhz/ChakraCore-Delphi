// L006 Повторное объявление let
// Неверный синтаксис проверяется отдельным сценарием.
try { new Function("let x=1;return x;")(); } catch(e) { var missing=new Error("Valid let declaration is not supported");missing.name="UnsupportedFeature";throw missing; }
return new Function("let x=1;let x=2;return x;")();
