// E008 Сброс состояния ошибки JSRT
// После JsGetAndClearException выполняется второй сценарий return 6*7 в том же контексте.
throw new Error("recoverable");
