// C006 instanceof при наследовании
// Экземпляр связан с обеими ступенями прототипа.
class A{}class B extends A{}var b=new B();return [b instanceof A,b instanceof B];
