// X010 Приватное поле класса
// Наличие обычных class не доказывает поддержку #private.
class A{#x=7;get(){return this.#x;}}return new A().get();
