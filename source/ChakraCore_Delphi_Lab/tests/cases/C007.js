// C007 this до super
// Отрицательный тест порядка инициализации наследника.
class A{}class B extends A{constructor(){this.x=1;super();}}new B();
