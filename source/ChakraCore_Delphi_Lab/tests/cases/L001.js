// L001 Блочная область let
// Внутреннее let не меняет внешнюю привязку.
let a="outside"; { let a="inside"; } return a;
