// C003 Статический метод
// Статический метод принадлежит классу.
class A{static answer(){return 42;}}return [A.answer(),typeof new A().answer];
