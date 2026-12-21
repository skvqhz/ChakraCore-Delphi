// C002 Наследование и super
// Конструктор и метод базового класса.
class A{constructor(x){this.x=x;}value(){return this.x;}}class B extends A{constructor(x){super(x);}value(){return super.value()+1;}}return new B(8).value();
