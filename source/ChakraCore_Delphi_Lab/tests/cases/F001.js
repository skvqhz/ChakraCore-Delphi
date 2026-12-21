// F001 Замыкание счётчика
// Состояние сохраняется между вызовами.
function counter(){var n=4;return function(){return ++n;};} var c=counter();return [c(),c(),c()];
