# Каталог тестов ChakraCore Delphi Lab

Всего сценариев: 177. Это исследовательский набор, а не сертификация ECMAScript.

Каждый файл выполняется в своём процессе. В режиме value тело помещается в функцию и результат сериализуется JSON.stringify. Строки сравниваются с ожидаемым JSON. Для ошибок сравнивается тип ошибки. Для async хост обрабатывает очередь продолжений.

PASS в группе границ хоста означает, что API действительно отсутствует. UNSUPPORTED сообщает об ошибке синтаксиса или отсутствии возможности у выбранной DLL; текст ошибки сохраняется. FAIL означает несовпадение результата.

## B001 Арифметика и приоритет

Группа: Базовые типы и операторы. Режим: value. Класс: core. Тайм-аут: 10000 мс.

Ожидается: `14`.

Умножение выполняется раньше сложения.

```javascript
return 2 + 3 * 4;
```

## B002 Строгое и нестрогое сравнение

Группа: Базовые типы и операторы. Режим: value. Класс: core. Тайм-аут: 10000 мс.

Ожидается: `[true,false,true,false]`.

Преобразование типов применяется только при нестрогом сравнении.

```javascript
return [1 == "1", 1 === "1", null == undefined, null === undefined];
```

## B003 Определение основных типов

Группа: Базовые типы и операторы. Режим: value. Класс: core. Тайм-аут: 10000 мс.

Ожидается: `["number","string","boolean","undefined","object","function"]`.

Сохраняется историческое значение typeof null.

```javascript
return [typeof 1,typeof "x",typeof true,typeof undefined,typeof null,typeof function(){}];
```

## B004 Отрицательный ноль

Группа: Базовые типы и операторы. Режим: value. Класс: core. Тайм-аут: 10000 мс.

Ожидается: `[true,true]`.

Знак нуля влияет на результат деления.

```javascript
return [1/0===Infinity,1/(-0)===-Infinity];
```

## B005 NaN и конечные числа

Группа: Базовые типы и операторы. Режим: value. Класс: core. Тайм-аут: 10000 мс.

Ожидается: `[true,false,false,true]`.

NaN не равен самому себе, Infinity не является конечным.

```javascript
return [isNaN(NaN),NaN===NaN,isFinite(Infinity),isFinite(12)];
```

## B006 Короткое замыкание

Группа: Базовые типы и операторы. Режим: value. Класс: core. Тайм-аут: 10000 мс.

Ожидается: `0`.

Правые части логических выражений не выполняются без необходимости.

```javascript
var n=0; false && n++; true || n++; return n;
```

## B007 Побитовые операции

Группа: Базовые типы и операторы. Режим: value. Класс: core. Тайм-аут: 10000 мс.

Ожидается: `[1,7,4,16,4294967295]`.

Побитовые операции используют 32-разрядное представление и в Win64.

```javascript
return [5&3,5|2,5^1,1<<4,(-1)>>>0];
```

## B008 Явное преобразование типов

Группа: Базовые типы и операторы. Режим: value. Класс: core. Тайм-аут: 10000 мс.

Ожидается: `[12.5,"false",false,true]`.

Пустая строка ложна, объект массива истинен.

```javascript
return [Number("12.5"),String(false),Boolean(""),Boolean([])];
```

## B009 Точность Number

Группа: Базовые типы и операторы. Режим: value. Класс: core. Тайм-аут: 10000 мс.

Ожидается: `[false,true]`.

Разрядность EXE не меняет семантику Number и его точность.

```javascript
return [0.1+0.2===0.3,9007199254740992+1===9007199254740992];
```

## B010 Строгий режим и глобальная переменная

Группа: Базовые типы и операторы. Режим: value. Класс: core. Тайм-аут: 10000 мс.

Ожидается: `"ReferenceError"`.

Необъявленное присваивание запрещено в strict mode.

```javascript
"use strict"; try { undeclaredLabVariable=1; } catch(e){ return e.name; } return "no error";
```

## L001 Блочная область let

Группа: Области видимости. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `"outside"`.

Внутреннее let не меняет внешнюю привязку.

```javascript
let a="outside"; { let a="inside"; } return a;
```

## L002 Блочная область const

Группа: Области видимости. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `"undefined"`.

Имя const недоступно за пределами блока.

```javascript
{ const local=1; } return typeof local;
```

## L003 Повторное присваивание const

Группа: Области видимости. Режим: throw:TypeError. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `TypeError`.

Проверяется реальный запрет повторного присваивания const.

```javascript
const x=1; x=2;
```

## L004 Объект внутри const изменяем

Группа: Области видимости. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `2`.

Const фиксирует привязку, но не замораживает объект.

```javascript
const x={a:1}; x.a=2; return x.a;
```

## L005 Временная мёртвая зона

Группа: Области видимости. Режим: throw:ReferenceError. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `ReferenceError`.

Обращение к let до инициализации должно завершиться ошибкой.

```javascript
return x; let x=1;
```

## L006 Повторное объявление let

Группа: Области видимости. Режим: throw:SyntaxError. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `SyntaxError`.

Неверный синтаксис проверяется отдельным сценарием.

```javascript
try { new Function("let x=1;return x;")(); } catch(e) { var missing=new Error("Valid let declaration is not supported");missing.name="UnsupportedFeature";throw missing; }
return new Function("let x=1;let x=2;return x;")();
```

## L007 Замыкания в цикле let

Группа: Области видимости. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `[0,1,2]`.

Каждая итерация let имеет собственную привязку.

```javascript
var f=[]; for(let i=0;i<3;i++){f.push(function(){return i;});} return f.map(function(x){return x();});
```

## L008 Замыкания в цикле var

Группа: Области видимости. Режим: value. Класс: core. Тайм-аут: 10000 мс.

Ожидается: `[3,3,3]`.

Контрольный пример отличает var от let.

```javascript
var f=[]; for(var i=0;i<3;i++){f.push(function(){return i;});} return f.map(function(x){return x();});
```

## F001 Замыкание счётчика

Группа: Функции и вызовы. Режим: value. Класс: core. Тайм-аут: 10000 мс.

Ожидается: `[5,6,7]`.

Состояние сохраняется между вызовами.

```javascript
function counter(){var n=4;return function(){return ++n;};} var c=counter();return [c(),c(),c()];
```

## F002 Значение параметра по умолчанию

Группа: Функции и вызовы. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `[7,7,null,3]`.

Проверяются отсутствие аргумента, undefined, null и явное число.

```javascript
function f(x=7){return x;} return [f(),f(undefined),f(null),f(3)];
```

## F003 Rest параметры

Группа: Функции и вызовы. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `[0,6]`.

Проверяются пустой и непустой списки аргументов.

```javascript
function sum(...xs){return xs.reduce(function(a,b){return a+b;},0);} return [sum(),sum(1,2,3)];
```

## F004 Стрелочная функция

Группа: Функции и вызовы. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `12`.

Изолированная проверка стрелочного синтаксиса.

```javascript
var twice=x=>x*2; return twice(6);
```

## F005 Лексический this у стрелки

Группа: Функции и вызовы. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `9`.

В отличие от исходного примера проверяется захват this.

```javascript
var o={n:9,f:function(){return (()=>this.n)();}};return o.f();
```

## F006 Стрелка не является конструктором

Группа: Функции и вызовы. Режим: throw:TypeError. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `TypeError`.

new не должен создавать экземпляр стрелочной функции.

```javascript
var f=()=>1; return new f();
```

## F007 Spread при вызове

Группа: Функции и вызовы. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `6`.

Spread проверяется отдельно от rest.

```javascript
function f(a,b,c){return a+b+c;} return f(...[1,2,3]);
```

## F008 bind call и apply

Группа: Функции и вызовы. Режим: value. Класс: core. Тайм-аут: 10000 мс.

Ожидается: `[6,9,12]`.

Проверяется передача this и аргументов.

```javascript
function f(a,b){return this.n+a+b;} return [f.call({n:1},2,3),f.apply({n:2},[3,4]),f.bind({n:3},4)(5)];
```

## F009 Рекурсия

Группа: Функции и вызовы. Режим: value. Класс: core. Тайм-аут: 10000 мс.

Ожидается: `5040`.

Рекурсивные вызовы с конечной глубиной.

```javascript
function fact(n){return n<2?1:n*fact(n-1);} return fact(7);
```

## F010 Значение arguments

Группа: Функции и вызовы. Режим: value. Класс: core. Тайм-аут: 10000 мс.

Ожидается: `[3,2,6]`.

Контроль обычной функции с arguments.

```javascript
function f(){return [arguments.length,arguments[0],arguments[2]];} return f(2,4,6);
```

## S001 Шаблонная строка

Группа: Строки и Unicode. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `"level 3"`.

Проверяется подстановка выражения.

```javascript
var x=3; return `level ${x}`;
```

## S002 Многострочный шаблон

Группа: Строки и Unicode. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `"first\nsecond"`.

Перенос строки должен сохраниться.

```javascript
return `first
second`;
```

## S003 Tagged template

Группа: Строки и Unicode. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `"a6b"`.

Функция получает сегменты шаблона и подстановки.

```javascript
function tag(s,x){return s[0]+(x*2)+s[1];} return tag`a${3}b`;
```

## S004 startsWith endsWith includes

Группа: Строки и Unicode. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `[true,true,true]`.

Наличие и работа методов поиска.

```javascript
if(!(typeof String.prototype.endsWith==="function" && typeof String.prototype.includes==="function" && typeof String.prototype.startsWith==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
return ["abcdef".startsWith("ab"),"abcdef".endsWith("ef"),"abcdef".includes("cd")];
```

## S005 repeat

Группа: Строки и Unicode. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `"ababab"`.

Повторение строки.

```javascript
if(!(typeof String.prototype.repeat==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
return "ab".repeat(3);
```

## S006 Кириллица и UTF16

Группа: Строки и Unicode. Режим: value. Класс: core. Тайм-аут: 10000 мс.

Ожидается: `"Привет, Delphi"`.

Полный круг UTF8 файл → UTF16 Delphi → JSRT → UTF16 → UTF8 отчёт.

```javascript
return "Привет, Delphi";
```

## S007 Суррогатная пара

Группа: Строки и Unicode. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `[2,128640,true]`.

Длина в UTF16 и кодовая точка имеют разные смыслы.

```javascript
if(!(typeof String.fromCodePoint==="function" && typeof String.prototype.codePointAt==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
var s="🚀"; return [s.length,s.codePointAt(0),String.fromCodePoint(0x1F680)===s];
```

## S008 Итерация Unicode строки

Группа: Строки и Unicode. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `2`.

Итератор строки объединяет суррогатную пару.

```javascript
if(!(typeof Array.from==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
return Array.from("A🚀").length;
```

## S009 trim и пустая строка

Группа: Строки и Unicode. Режим: value. Класс: core. Тайм-аут: 10000 мс.

Ожидается: `["x",0]`.

Удаление пробельных символов.

```javascript
return ["  x \r\n".trim(),"".length];
```

## S010 Нулевой символ в строке

Группа: Строки и Unicode. Режим: value. Класс: core. Тайм-аут: 10000 мс.

Ожидается: `[3,0]`.

Передача значений с нулевым символом не должна обрезаться.

```javascript
return ["a\u0000b".length,"a\u0000b".charCodeAt(1)];
```

## A001 Полная цепочка filter map reduce

Группа: Массивы. Режим: value. Класс: core. Тайм-аут: 10000 мс.

Ожидается: `[[4,16,36],56,[1,2,3,4,5,6]]`.

Проверяются промежуточный массив, сумма и неизменность исходного.

```javascript
var src=[1,2,3,4,5,6]; var out=src.filter(function(x){return x%2===0;}).map(function(x){return x*x;});return [out,out.reduce(function(a,b){return a+b;},0),src];
```

## A002 reduce пустого массива с начальным значением

Группа: Массивы. Режим: value. Класс: core. Тайм-аут: 10000 мс.

Ожидается: `9`.

Начальное значение возвращается без вызова callback.

```javascript
return [].reduce(function(a,b){return a+b;},9);
```

## A003 reduce пустого массива без начального значения

Группа: Массивы. Режим: throw:TypeError. Класс: core. Тайм-аут: 10000 мс.

Ожидается: `TypeError`.

Ожидаемое исключение является успешным результатом отрицательного теста.

```javascript
return [].reduce(function(a,b){return a+b;});
```

## A004 Пропуски в массиве

Группа: Массивы. Режим: value. Класс: core. Тайм-аут: 10000 мс.

Ожидается: `[3,1,false,true]`.

map не вызывает callback для отсутствующих элементов.

```javascript
var a=[]; a[2]=3; var calls=0; a.map(function(x){calls++;return x;}); return [a.length,calls,0 in a,2 in a];
```

## A005 find и findIndex

Группа: Массивы. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `[5,1]`.

Поиск значения и индекса.

```javascript
if(!(typeof Array.prototype.find==="function" && typeof Array.prototype.findIndex==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
var a=[2,5,8];return [a.find(x=>x>4),a.findIndex(x=>x>4)];
```

## A006 Array.from с преобразованием

Группа: Массивы. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `[6,12]`.

Преобразование array-like и map callback.

```javascript
if(!(typeof Array.from==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
return Array.from({0:2,1:4,length:2},x=>x*3);
```

## A007 Array.of

Группа: Массивы. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `[[3],3]`.

Один аргумент имеет разный смысл у Array.of и Array.

```javascript
if(!(typeof Array.of==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
return [Array.of(3),new Array(3).length];
```

## A008 fill и copyWithin

Группа: Массивы. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `[[1,3,4,4],[0,7,7]]`.

Проверяются изменения элементов и границы диапазона.

```javascript
if(!(typeof Array.prototype.copyWithin==="function" && typeof Array.prototype.fill==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
var a=[1,2,3,4];a.copyWithin(1,2);return [a,[0,0,0].fill(7,1)];
```

## A009 some и every

Группа: Массивы. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `[true,true,true]`.

Включён пограничный случай пустого массива.

```javascript
return [[1,2,3].some(x=>x>2),[1,2,3].every(x=>x>0),[].every(x=>false)];
```

## A010 Spread массива

Группа: Массивы. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `[0,1,2,3]`.

Разворачивание массива при создании нового.

```javascript
var a=[1,2];return [0,...a,3];
```

## A011 Деструктуризация массива

Группа: Массивы. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `[1,3,[4,5]]`.

Пропуск элемента и остаток массива.

```javascript
var [a,,c,...tail]=[1,2,3,4,5];return [a,c,tail];
```

## A012 Сортировка с компаратором

Группа: Массивы. Режим: value. Класс: core. Тайм-аут: 10000 мс.

Ожидается: `[1,2,10]`.

Без числового компаратора результат был бы другим.

```javascript
return [10,2,1].sort(function(a,b){return a-b;});
```

## O001 Деструктуризация объекта

Группа: Объекты и свойства. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `["Ada",3]`.

Переименование и значение по умолчанию.

```javascript
var {name:n,level=3}={name:"Ada"};return [n,level];
```

## O002 Сокращённая запись свойств

Группа: Объекты и свойства. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `8`.

Сокращённое поле и метод объекта.

```javascript
var x=4;var o={x,twice(){return this.x*2;}};return o.twice();
```

## O003 Вычисляемое имя свойства

Группа: Объекты и свойства. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `75`.

Имя свойства вычисляется из выражения.

```javascript
var k="hp";return ({[k]:75}).hp;
```

## O004 Object.assign

Группа: Объекты и свойства. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `{"a":3,"b":2}`.

Поздний источник заменяет совпадающее поле.

```javascript
if(!(typeof Object.assign==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
return Object.assign({a:1},{b:2},{a:3});
```

## O005 Object.is

Группа: Объекты и свойства. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `[true,false,false,true]`.

Отличия Object.is от ===.

```javascript
if(!(typeof Object.is==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
return [Object.is(NaN,NaN),Object.is(0,-0),NaN===NaN,0===-0];
```

## O006 Getter и setter

Группа: Объекты и свойства. Режим: value. Класс: core. Тайм-аут: 10000 мс.

Ожидается: `6`.

Вызов аксессоров свойства.

```javascript
var o={_n:0,get n(){return this._n;},set n(v){this._n=v*2;}};o.n=3;return o.n;
```

## O007 Запрет записи после freeze

Группа: Объекты и свойства. Режим: throw:TypeError. Класс: core. Тайм-аут: 10000 мс.

Ожидается: `TypeError`.

В строгом режиме изменение frozen свойства вызывает ошибку.

```javascript
"use strict";var o=Object.freeze({x:1});o.x=2;
```

## O008 Дескриптор свойства

Группа: Объекты и свойства. Режим: value. Класс: core. Тайм-аут: 10000 мс.

Ожидается: `[7,0]`.

Не перечисляемое свойство сохраняет значение.

```javascript
var o={};Object.defineProperty(o,"x",{value:7,enumerable:false});return [o.x,Object.keys(o).length];
```

## O009 Прототип

Группа: Объекты и свойства. Режим: value. Класс: core. Тайм-аут: 10000 мс.

Ожидается: `[3,false,["y"]]`.

Унаследованное поле отличается от собственного.

```javascript
var p={x:3};var o=Object.create(p);o.y=4;return [o.x,o.hasOwnProperty("x"),Object.keys(o)];
```

## O010 Установка прототипа

Группа: Объекты и свойства. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `9`.

Отдельная проверка Object.setPrototypeOf.

```javascript
if(!(typeof Object.setPrototypeOf==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
var o={};Object.setPrototypeOf(o,{x:9});return o.x;
```

## C001 Класс и конструктор

Группа: Классы. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `8`.

Создание экземпляра и вызов метода.

```javascript
class A{constructor(x){this.x=x;}value(){return this.x;}}return new A(8).value();
```

## C002 Наследование и super

Группа: Классы. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `9`.

Конструктор и метод базового класса.

```javascript
class A{constructor(x){this.x=x;}value(){return this.x;}}class B extends A{constructor(x){super(x);}value(){return super.value()+1;}}return new B(8).value();
```

## C003 Статический метод

Группа: Классы. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `[42,"undefined"]`.

Статический метод принадлежит классу.

```javascript
class A{static answer(){return 42;}}return [A.answer(),typeof new A().answer];
```

## C004 Аксессоры класса

Группа: Классы. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `8`.

Getter и setter в class.

```javascript
class A{get x(){return this.v*2;}set x(n){this.v=n;}}var a=new A();a.x=4;return a.x;
```

## C005 Класс нельзя вызвать без new

Группа: Классы. Режим: throw:TypeError. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `TypeError`.

Проверяется поведение класса при неверном вызове.

```javascript
class A{} A();
```

## C006 instanceof при наследовании

Группа: Классы. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `[true,true]`.

Экземпляр связан с обеими ступенями прототипа.

```javascript
class A{}class B extends A{}var b=new B();return [b instanceof A,b instanceof B];
```

## C007 this до super

Группа: Классы. Режим: throw:ReferenceError. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `ReferenceError`.

Отрицательный тест порядка инициализации наследника.

```javascript
class A{}class B extends A{constructor(){this.x=1;super();}}new B();
```

## M001 Изменение Map

Группа: Map Set и слабые коллекции. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `[3,2,true]`.

Запись, обновление и размер.

```javascript
if(!(typeof Map==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
var m=new Map();m.set("potion",2).set("key",1);m.set("potion",3);return [m.get("potion"),m.size,m.has("key")];
```

## M002 Порядок обхода Map

Группа: Map Set и слабые коллекции. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `["b","a"]`.

Обход следует порядку вставки.

```javascript
if(!(typeof Map==="function" && typeof Array.from==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
return Array.from(new Map([["b",2],["a",1]]).keys());
```

## M003 Ключи Map являются объектами

Группа: Map Set и слабые коллекции. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `[2,1,2]`.

Разные объекты не сливаются в один ключ.

```javascript
if(!(typeof Map==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
var a={},b={};var m=new Map([[a,1],[b,2]]);return [m.size,m.get(a),m.get(b)];
```

## M004 Удаление и clear

Группа: Map Set и слабые коллекции. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `[true,0]`.

Проверяются оба способа удаления.

```javascript
if(!(typeof Map==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
var m=new Map([[1,2]]);var d=m.delete(1);m.set(2,3);m.clear();return [d,m.size];
```

## M005 Уникальность Set

Группа: Map Set и слабые коллекции. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `[2,["fire","ice"]]`.

Повтор устраняется, порядок сохраняется.

```javascript
if(!(typeof Set==="function" && typeof Array.from==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
var s=new Set(["fire","ice","fire"]);return [s.size,Array.from(s)];
```

## M006 NaN и нули в Set

Группа: Map Set и слабые коллекции. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `[2,true]`.

Коллекция использует SameValueZero.

```javascript
if(!(typeof Set==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
var s=new Set([NaN,NaN,0,-0]);return [s.size,s.has(NaN)];
```

## M007 WeakMap

Группа: Map Set и слабые коллекции. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `[9,true,"undefined"]`.

Функциональность WeakMap; сборка мусора не оценивается.

```javascript
if(!(typeof Map==="function" && typeof WeakMap==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
var k={};var w=new WeakMap();w.set(k,9);return [w.get(k),w.has(k),typeof w.size];
```

## M008 WeakMap отвергает числовой ключ

Группа: Map Set и слабые коллекции. Режим: throw:TypeError. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `TypeError`.

Обычное число не является допустимым слабым ключом.

```javascript
if(!(typeof Map==="function" && typeof WeakMap==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
var w=new WeakMap();w.set(1,2);
```

## M009 WeakSet

Группа: Map Set и слабые коллекции. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `[true,true,false]`.

Добавление и удаление объекта.

```javascript
if(!(typeof Set==="function" && typeof WeakSet==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
var k={};var s=new WeakSet([k]);return [s.has(k),s.delete(k),s.has(k)];
```

## P001 Уникальные Symbol

Группа: Symbol Proxy и Reflect. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `false`.

Одинаковое описание не делает символы одинаковыми.

```javascript
if(!(typeof Symbol==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
return Symbol("x")===Symbol("x");
```

## P002 Реестр Symbol.for

Группа: Symbol Proxy и Reflect. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `[true,"x"]`.

Глобальный реестр и обратный поиск.

```javascript
if(!(typeof Symbol==="function" && typeof Symbol.for==="function" && typeof Symbol.keyFor==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
return [Symbol.for("x")===Symbol.for("x"),Symbol.keyFor(Symbol.for("x"))];
```

## P003 Символьные ключи доступны рефлексии

Группа: Symbol Proxy и Reflect. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `[1,1,99]`.

Symbol не делает поле секретным.

```javascript
if(!(typeof Symbol==="function" && typeof Object.getOwnPropertySymbols==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
var k=Symbol("s");var o={title:"a"};o[k]=99;return [Object.keys(o).length,Object.getOwnPropertySymbols(o).length,o[k]];
```

## P004 Ловушка get

Группа: Symbol Proxy и Reflect. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `8`.

Перехват чтения свойства.

```javascript
if(!(typeof Proxy==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
var p=new Proxy({x:4},{get(t,k){return k==="x"?t[k]*2:t[k];}});return p.x;
```

## P005 Строгий валидатор hp

Группа: Symbol Proxy и Reflect. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `[4,75]`.

Исправляет пропуск NaN и Infinity из исходного примера.

```javascript
if(!(typeof Proxy==="function" && typeof Number.isFinite==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
var p=new Proxy({hp:100},{set(t,k,v){if(k==="hp"&&(!Number.isFinite(v)||v<0))throw new RangeError("invalid hp");t[k]=v;return true;}});var rejected=0;[-1,NaN,Infinity,"5"].forEach(function(v){try{p.hp=v;}catch(e){if(e instanceof RangeError)rejected++;}});p.hp=75;return [rejected,p.hp];
```

## P006 Ограничение исходного валидатора

Группа: Symbol Proxy и Reflect. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `[true,true]`.

Контрольный тест показывает, почему исходное условие недостаточно.

```javascript
var accepted=[];[NaN,Infinity].forEach(function(v){accepted.push(!(typeof v!=="number"||v<0));});return accepted;
```

## P007 Отозванный Proxy

Группа: Symbol Proxy и Reflect. Режим: throw:TypeError. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `TypeError`.

После revoke чтение должно завершиться ошибкой.

```javascript
if(!(typeof Proxy==="function" && typeof Proxy.revocable==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
var r=Proxy.revocable({x:1},{});r.revoke();return r.proxy.x;
```

## P008 Reflect.ownKeys

Группа: Symbol Proxy и Reflect. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `[2,"symbol"]`.

Возвращаются строковые и символьные ключи.

```javascript
if(!(typeof Reflect==="object" && typeof Symbol==="function" && typeof Reflect.ownKeys==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
var s=Symbol("s"),o={x:1};o[s]=2;return [Reflect.ownKeys(o).length,typeof Reflect.ownKeys(o)[1]];
```

## P009 Reflect.apply

Группа: Symbol Proxy и Reflect. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `6`.

Вызов функции с заданным this.

```javascript
if(!(typeof Reflect==="object" && typeof Reflect.apply==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
return Reflect.apply(function(a,b){return this.n+a+b;},{n:1},[2,3]);
```

## I001 Генератор выдаёт значения

Группа: Итераторы и генераторы. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `[101,102,103]`.

Проверяется последовательность через протокол итерации.

```javascript
if(!(typeof Array.from==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
function* g(){yield 101;yield 102;yield 103;}return Array.from(g());
```

## I002 Завершение генератора

Группа: Итераторы и генераторы. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `[{"value":1,"done":false},{"value":9,"done":true},{"done":true}]`.

Проверяется done, return и повторный next после завершения.

```javascript
function* g(){yield 1;return 9;}var x=g();return [x.next(),x.next(),x.next()];
```

## I003 Передача в next

Группа: Итераторы и генераторы. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `14`.

Аргумент next становится результатом yield.

```javascript
function* g(){var x=yield 1;yield x*2;}var a=g();a.next();return a.next(7).value;
```

## I004 Делегирование yield star

Группа: Итераторы и генераторы. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `[1,2,3]`.

yield* делегирует обход другому iterable.

```javascript
if(!(typeof Array.from==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
function* g(){yield* [1,2];yield 3;}return Array.from(g());
```

## I005 for of

Группа: Итераторы и генераторы. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `[6,8,10]`.

Отдельная проверка for...of.

```javascript
var out=[];for(var x of [3,4,5])out.push(x*2);return out;
```

## I006 Пользовательский итератор

Группа: Итераторы и генераторы. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `[1,2,3]`.

Проверяется ручная реализация iterator protocol.

```javascript
if(!(typeof Symbol==="function" && typeof Array.from==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
var o={[Symbol.iterator]:function(){var n=0;return {next:function(){return n<3?{value:++n,done:false}:{done:true};}};}};return Array.from(o);
```

## I007 Закрытие итератора при break

Группа: Итераторы и генераторы. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `true`.

for...of вызывает return при досрочном выходе.

```javascript
if(!(typeof Symbol==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
var closed=false;var o={[Symbol.iterator]:function(){return {next:function(){return {value:1,done:false};},return:function(){closed=true;return {done:true};}};}};for(var x of o){break;}return closed;
```

## I008 return генератора

Группа: Итераторы и генераторы. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `[{"value":2,"done":false},{"value":9,"done":true}]`.

Выполнение finally при досрочном завершении.

```javascript
function* g(){try{yield 1;}finally{yield 2;}}var a=g();a.next();return [a.return(9),a.next()];
```

## T001 Uint8Array чтение и запись

Группа: Бинарные данные. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `[true,3,[10,25,30]]`.

Полная проверка всех элементов.

```javascript
if(!(typeof Uint8Array==="function" && typeof Array.from==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
var a=new Uint8Array([10,20,30]);a[1]+=5;return [a instanceof Uint8Array,a.length,Array.from(a)];
```

## T002 Преобразование Uint8Array

Группа: Бинарные данные. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `[0,255,1]`.

Переполнение, отрицательное значение и дробная часть.

```javascript
if(!(typeof Uint8Array==="function" && typeof Array.from==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
return Array.from(new Uint8Array([256,-1,1.9]));
```

## T003 Общий ArrayBuffer

Группа: Бинарные данные. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `[9,4]`.

Представления видят один и тот же буфер.

```javascript
if(!(typeof ArrayBuffer==="function" && typeof Uint8Array==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
var b=new ArrayBuffer(4);var a=new Uint8Array(b);var c=new Uint8Array(b);a[0]=9;return [c[0],b.byteLength];
```

## T004 DataView порядок байтов

Группа: Бинарные данные. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `[18,52]`.

Проверяется явно заданный big-endian.

```javascript
if(!(typeof ArrayBuffer==="function" && typeof DataView==="function" && typeof Uint8Array==="function" && typeof Array.from==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
var b=new ArrayBuffer(2),v=new DataView(b);v.setUint16(0,0x1234,false);return Array.from(new Uint8Array(b));
```

## T005 subarray разделяет память

Группа: Бинарные данные. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `[1,8,3]`.

Изменение view отражается в исходном массиве.

```javascript
if(!(typeof Uint8Array==="function" && typeof Array.from==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
var a=new Uint8Array([1,2,3]);var b=a.subarray(1);b[0]=8;return Array.from(a);
```

## T006 slice копирует память

Группа: Бинарные данные. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `[1,2,3]`.

Копия не меняет исходный буфер.

```javascript
if(!(typeof Uint8Array==="function" && typeof Array.from==="function" && typeof Uint8Array.prototype.slice==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
var a=new Uint8Array([1,2,3]);var b=a.slice(1);b[0]=8;return Array.from(a);
```

## T007 DataView за границей

Группа: Бинарные данные. Режим: throw:RangeError. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `RangeError`.

Выход за диапазон обрабатывается исключением.

```javascript
if(!(typeof ArrayBuffer==="function" && typeof DataView==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
return new DataView(new ArrayBuffer(2)).getUint32(0);
```

## T008 Float64Array

Группа: Бинарные данные. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `[8,3.75]`.

Размер элемента не зависит от Win32 или Win64.

```javascript
if(!(typeof Float64Array==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
var a=new Float64Array([1.5,2.25]);return [a.BYTES_PER_ELEMENT,a[0]+a[1]];
```

## J001 Сериализация и восстановление

Группа: JSON. Режим: value. Класс: core. Тайм-аут: 10000 мс.

Ожидается: `{"engine":"ChakraCore","working":true,"tests":13}`.

Контроль типов простого объекта.

```javascript
var o={engine:"ChakraCore",working:true,tests:13};return JSON.parse(JSON.stringify(o));
```

## J002 Unicode и экранирование JSON

Группа: JSON. Режим: value. Класс: core. Тайм-аут: 10000 мс.

Ожидается: `true`.

Переносы, кавычки и обратный слеш не теряются.

```javascript
var s="Привет\n\"x\"\\end";return JSON.parse(JSON.stringify(s))===s;
```

## J003 Некорректный JSON

Группа: JSON. Режим: throw:SyntaxError. Класс: core. Тайм-аут: 10000 мс.

Ожидается: `SyntaxError`.

Парсер обязан отвергнуть повреждённый JSON.

```javascript
return JSON.parse("{broken}");
```

## J004 Циклическая ссылка

Группа: JSON. Режим: throw:TypeError. Класс: core. Тайм-аут: 10000 мс.

Ожидается: `TypeError`.

Циклические структуры без преобразователя не сериализуются.

```javascript
var o={};o.self=o;return JSON.stringify(o);
```

## J005 undefined в JSON

Группа: JSON. Режим: value. Класс: core. Тайм-аут: 10000 мс.

Ожидается: `["{\"y\":1}","[null,1]"]`.

Поля объекта и элементы массива обрабатываются по-разному.

```javascript
return [JSON.stringify({x:undefined,y:1}),JSON.stringify([undefined,1])];
```

## J006 NaN и Infinity в JSON

Группа: JSON. Режим: value. Класс: core. Тайм-аут: 10000 мс.

Ожидается: `"[null,null,null]"`.

Специальные числа становятся null.

```javascript
return JSON.stringify([NaN,Infinity,-Infinity]);
```

## J007 Функция reviver

Группа: JSON. Режим: value. Класс: core. Тайм-аут: 10000 мс.

Ожидается: `6`.

Преобразование значения при восстановлении.

```javascript
return JSON.parse("{\"n\":3}",function(k,v){return k==="n"?v*2:v;}).n;
```

## J008 Метод toJSON

Группа: JSON. Режим: value. Класс: core. Тайм-аут: 10000 мс.

Ожидается: `"{\"x\":7}"`.

Настройка сериализованного представления.

```javascript
return JSON.stringify({toJSON:function(){return {x:7};}});
```

## E001 Перехват TypeError

Группа: Исключения и ошибки. Режим: value. Класс: core. Тайм-аут: 10000 мс.

Ожидается: `["TypeError","demo",true]`.

Контроль вручную созданной ошибки.

```javascript
try{throw new TypeError("demo");}catch(e){return [e.name,e.message,e instanceof TypeError];}
```

## E002 Автоматический TypeError

Группа: Исключения и ошибки. Режим: throw:TypeError. Класс: core. Тайм-аут: 10000 мс.

Ожидается: `TypeError`.

В отличие от исходного примера ошибку порождает операция.

```javascript
var x=null;return x.missing;
```

## E003 Автоматический ReferenceError

Группа: Исключения и ошибки. Режим: throw:ReferenceError. Класс: core. Тайм-аут: 10000 мс.

Ожидается: `ReferenceError`.

Обращение к неизвестному идентификатору.

```javascript
return unknownLabIdentifier;
```

## E004 RangeError массива

Группа: Исключения и ошибки. Режим: throw:RangeError. Класс: core. Тайм-аут: 10000 мс.

Ожидается: `RangeError`.

Недопустимая длина массива.

```javascript
return new Array(-1);
```

## E005 SyntaxError исходного файла

Группа: Исключения и ошибки. Режим: throw:SyntaxError. Класс: core. Тайм-аут: 10000 мс.

Ожидается: `SyntaxError`.

Проверяется ошибка разбора отдельного файла.

```javascript
return (1 + ;
```

## E006 Выполнение finally

Группа: Исключения и ошибки. Режим: value. Класс: core. Тайм-аут: 10000 мс.

Ожидается: `[1,2,3]`.

Порядок try, catch и finally.

```javascript
var a=[];try{a.push(1);throw new Error("x");}catch(e){a.push(2);}finally{a.push(3);}return a;
```

## E007 Ошибка пересекает границу функции

Группа: Исключения и ошибки. Режим: value. Класс: core. Тайм-аут: 10000 мс.

Ожидается: `"inside"`.

Ошибка передаётся вызывающему коду.

```javascript
function f(){throw new Error("inside");}try{f();}catch(e){return e.message;}
```

## E008 Сброс состояния ошибки JSRT

Группа: Исключения и ошибки. Режим: recovery. Класс: host. Тайм-аут: 10000 мс.

Ожидается: `42`.

После JsGetAndClearException выполняется второй сценарий return 6*7 в том же контексте.

```javascript
throw new Error("recoverable");
```

## N001 Number.isFinite без приведения

Группа: Числа Math даты и RegExp. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `[true,false,false,false]`.

Строгое различение числа и строки.

```javascript
if(!(typeof Number.isFinite==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
return [Number.isFinite(3),Number.isFinite("3"),Number.isFinite(NaN),Number.isFinite(Infinity)];
```

## N002 Number.isInteger

Группа: Числа Math даты и RegExp. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `[true,false,false]`.

Целое число и пограничные значения.

```javascript
if(!(typeof Number.isInteger==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
return [Number.isInteger(3),Number.isInteger(3.5),Number.isInteger(Infinity)];
```

## N003 Безопасные целые

Группа: Числа Math даты и RegExp. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `[9007199254740991,true,false]`.

Граница точного представления целых Number.

```javascript
if(!(typeof Number.isSafeInteger==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
return [Number.MAX_SAFE_INTEGER,Number.isSafeInteger(9007199254740991),Number.isSafeInteger(9007199254740992)];
```

## N004 Math.trunc sign imul

Группа: Числа Math даты и RegExp. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `[-2,-1,-5]`.

Проверка расширений Math.

```javascript
if(!(typeof Math.imul==="function" && typeof Math.sign==="function" && typeof Math.trunc==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
return [Math.trunc(-2.9),Math.sign(-3),Math.imul(0xFFFFFFFF,5)];
```

## N005 Date UTC

Группа: Числа Math даты и RegExp. Режим: value. Класс: core. Тайм-аут: 10000 мс.

Ожидается: `[2020,0,2,"2020-01-02T03:04:05.000Z"]`.

Тест не зависит от часового пояса виртуальной машины.

```javascript
var d=new Date(Date.UTC(2020,0,2,3,4,5));return [d.getUTCFullYear(),d.getUTCMonth(),d.getUTCDate(),d.toISOString()];
```

## N006 Некорректная дата

Группа: Числа Math даты и RegExp. Режим: value. Класс: core. Тайм-аут: 10000 мс.

Ожидается: `true`.

Некорректная дата имеет NaN в значении времени.

```javascript
return isNaN(new Date("not-a-date").getTime());
```

## N007 Группы RegExp

Группа: Числа Math даты и RegExp. Режим: value. Класс: core. Тайм-аут: 10000 мс.

Ожидается: `["item","42"]`.

Захваты строковой и числовой части.

```javascript
return /([a-z]+)-(\d+)/.exec("item-42").slice(1);
```

## N008 Флаг unicode

Группа: Числа Math даты и RegExp. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `true`.

Один символ за пределами BMP в unicode режиме.

```javascript
return /^.$/u.test("🚀");
```

## N009 Sticky RegExp

Группа: Числа Math даты и RegExp. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `["a",2]`.

Поиск начинается строго с lastIndex.

```javascript
var r=/a/y;r.lastIndex=1;return [r.exec("ba")[0],r.lastIndex];
```

## Q001 Promise.resolve и then

Группа: Promise и async await. Режим: async. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `42`.

Delphi регистрирует callback и выполняет очередь продолжений.

```javascript
if(!(typeof Promise==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
Promise.resolve(21).then(function(x){__labActual=x*2;});
```

## Q002 Синхронный код раньше then

Группа: Promise и async await. Режим: async. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `["start","end","then"]`.

Проверяется последовательность, а не только наличие Promise.

```javascript
if(!(typeof Promise==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
var log=["start"];Promise.resolve().then(function(){log.push("then");__labActual=log;});log.push("end");
```

## Q003 Цепочка Promise

Группа: Promise и async await. Режим: async. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `20`.

Продолжения могут добавлять новые задачи в ту же очередь.

```javascript
if(!(typeof Promise==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
Promise.resolve(2).then(function(x){return x+3;}).then(function(x){__labActual=x*4;});
```

## Q004 Promise rejection и catch

Группа: Promise и async await. Режим: async. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `"expected"`.

Отклонение обрабатывается внутри JavaScript.

```javascript
if(!(typeof Promise==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
Promise.reject(new Error("expected")).catch(function(e){__labActual=e.message;});
```

## Q005 Promise.all порядок

Группа: Promise и async await. Режим: async. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `[3,1]`.

Результат сохраняет порядок входов.

```javascript
if(!(typeof Promise==="function" && typeof Promise.all==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
Promise.all([Promise.resolve(3),Promise.resolve(1)]).then(function(x){__labActual=x;});
```

## Q006 Promise.race

Группа: Promise и async await. Режим: async. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `"first"`.

Победитель определяется очередью готовых продолжений.

```javascript
if(!(typeof Promise==="function" && typeof Promise.race==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
Promise.race([Promise.resolve("first"),Promise.resolve("second")]).then(function(x){__labActual=x;});
```

## Q007 Тогдаемый объект

Группа: Promise и async await. Режим: async. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `8`.

Обработка thenable через Promise.resolve.

```javascript
if(!(typeof Promise==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
Promise.resolve({then:function(resolve){resolve(8);}}).then(function(x){__labActual=x;});
```

## Q008 async и await

Группа: Promise и async await. Режим: async. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `6`.

Проверяются синтаксис async/await и обслуживание продолжений.

```javascript
if(!(typeof Promise==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
async function f(){return (await Promise.resolve(5))+1;}f().then(function(x){__labActual=x;});
```

## Q009 Исключение внутри async

Группа: Promise и async await. Режим: async. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `["TypeError","async error"]`.

Ошибка async функции становится rejected Promise.

```javascript
async function f(){throw new TypeError("async error");}f().catch(function(e){__labActual=[e.name,e.message];});
```

## Q010 Контроль без обработки очереди

Группа: Promise и async await. Режим: nopump. Класс: host. Тайм-аут: 10000 мс.

Ожидается: `"sync"`.

Продолжение оставлено в очереди намеренно; PASS означает подтверждение необходимости pump.

```javascript
__labActual="sync";Promise.resolve().then(function(){__labActual="then";});
```

## H001 Нативная функция hostAdd

Группа: Взаимодействие с Delphi хостом. Режим: value. Класс: host. Тайм-аут: 10000 мс.

Ожидается: `42`.

JavaScript вызывает callback Delphi, числа передаются через JSRT.

```javascript
return hostAdd(20,22);
```

## H002 Дробные числа через hostAdd

Группа: Взаимодействие с Delphi хостом. Режим: value. Класс: host. Тайм-аут: 10000 мс.

Ожидается: `3.75`.

Double проходит границу языка без округления к Integer.

```javascript
return hostAdd(1.5,2.25);
```

## H003 Проверка типов в native callback

Группа: Взаимодействие с Delphi хостом. Режим: throw:TypeError. Класс: host. Тайм-аут: 10000 мс.

Ожидается: `TypeError`.

Delphi создаёт TypeError через JSRT; исключение не пересекает C ABI.

```javascript
return hostAdd("x",1);
```

## H004 Проверка количества аргументов callback

Группа: Взаимодействие с Delphi хостом. Режим: throw:TypeError. Класс: host. Тайм-аут: 10000 мс.

Ожидается: `TypeError`.

Callback корректно учитывает служебный аргумент this.

```javascript
return hostAdd(1);
```

## H005 Сборщик мусора и повторное выполнение

Группа: Взаимодействие с Delphi хостом. Режим: gc. Класс: host. Тайм-аут: 10000 мс.

Ожидается: `42`.

После выполнения Delphi вызывает JsCollectGarbage и запускает контроль 6*7.

```javascript
var a=[];for(var i=0;i<5000;i++)a.push({i:i});a=null;return 42;
```

## H006 Архитектура передана хостом

Группа: Взаимодействие с Delphi хостом. Режим: value. Класс: host. Тайм-аут: 10000 мс.

Ожидается: `true`.

В отчёте отдельно записывается конкретное значение Win32 или Win64.

```javascript
return typeof __hostArchitecture==="string" && (__hostPointerBits===32||__hostPointerBits===64);
```

## H007 Независимость окружения теста

Группа: Взаимодействие с Delphi хостом. Режим: value. Класс: host. Тайм-аут: 10000 мс.

Ожидается: `"undefined"`.

Каждый тест имеет отдельный процесс и runtime.

```javascript
return typeof markerFromAnotherTest;
```

## H008 Создание локального состояния

Группа: Взаимодействие с Delphi хостом. Режим: value. Класс: host. Тайм-аут: 10000 мс.

Ожидается: `7`.

Состояние этого теста не должно попадать в другой worker.

```javascript
var markerFromAnotherTest=7;return markerFromAnotherTest;
```

## H009 Watchdog бесконечного цикла

Группа: Взаимодействие с Delphi хостом. Режим: watchdog. Класс: host. Тайм-аут: 2500 мс.

Ожидается: `TIMEOUT`.

PASS ставится родителем только после подтверждения входа worker в выполнение сценария.

```javascript
hostMarkStarted();while(true){}
```

## ENV01 Отсутствие window

Группа: Границы готового хоста. Режим: value. Класс: host. Тайм-аут: 10000 мс.

Ожидается: `"undefined"`.

PASS подтверждает отсутствие window в этом хосте. Это не означает отсутствие API в браузере или Node.js.

```javascript
return typeof window;
```

## ENV02 Отсутствие document

Группа: Границы готового хоста. Режим: value. Класс: host. Тайм-аут: 10000 мс.

Ожидается: `"undefined"`.

PASS подтверждает отсутствие document в этом хосте. Это не означает отсутствие API в браузере или Node.js.

```javascript
return typeof document;
```

## ENV03 Отсутствие fetch

Группа: Границы готового хоста. Режим: value. Класс: host. Тайм-аут: 10000 мс.

Ожидается: `"undefined"`.

PASS подтверждает отсутствие fetch в этом хосте. Это не означает отсутствие API в браузере или Node.js.

```javascript
return typeof fetch;
```

## ENV04 Отсутствие setTimeout

Группа: Границы готового хоста. Режим: value. Класс: host. Тайм-аут: 10000 мс.

Ожидается: `"undefined"`.

PASS подтверждает отсутствие setTimeout в этом хосте. Это не означает отсутствие API в браузере или Node.js.

```javascript
return typeof setTimeout;
```

## ENV05 Отсутствие require

Группа: Границы готового хоста. Режим: value. Класс: host. Тайм-аут: 10000 мс.

Ожидается: `"undefined"`.

PASS подтверждает отсутствие require в этом хосте. Это не означает отсутствие API в браузере или Node.js.

```javascript
return typeof require;
```

## ENV06 Отсутствие process

Группа: Границы готового хоста. Режим: value. Класс: host. Тайм-аут: 10000 мс.

Ожидается: `"undefined"`.

PASS подтверждает отсутствие process в этом хосте. Это не означает отсутствие API в браузере или Node.js.

```javascript
return typeof process;
```

## ENV07 Отсутствие console

Группа: Границы готового хоста. Режим: value. Класс: host. Тайм-аут: 10000 мс.

Ожидается: `"undefined"`.

PASS подтверждает отсутствие console в этом хосте. Это не означает отсутствие API в браузере или Node.js.

```javascript
return typeof console;
```

## ENV08 Отсутствие XMLHttpRequest

Группа: Границы готового хоста. Режим: value. Класс: host. Тайм-аут: 10000 мс.

Ожидается: `"undefined"`.

PASS подтверждает отсутствие XMLHttpRequest в этом хосте. Это не означает отсутствие API в браузере или Node.js.

```javascript
return typeof XMLHttpRequest;
```

## ENV09 Отсутствие localStorage

Группа: Границы готового хоста. Режим: value. Класс: host. Тайм-аут: 10000 мс.

Ожидается: `"undefined"`.

PASS подтверждает отсутствие localStorage в этом хосте. Это не означает отсутствие API в браузере или Node.js.

```javascript
return typeof localStorage;
```

## ENV10 import нельзя запускать как обычный script

Группа: Границы готового хоста. Режим: throw:SyntaxError. Класс: host. Тайм-аут: 10000 мс.

Ожидается: `SyntaxError`.

В этом хосте нет загрузчика модулей. Проверяется classic-script режим JSRT.

```javascript
import x from "missing-module.js";return x;
```

## X001 Оператор возведения в степень

Группа: Современные возможности вне ES2015. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `1024`.

Выявляет поддержку оператора exponentiation.

```javascript
return 2 ** 10;
```

## X002 Array.includes и NaN

Группа: Современные возможности вне ES2015. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `true`.

Отличается от indexOf по обработке NaN.

```javascript
if(!(typeof Array.prototype.includes==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
return [1,NaN].includes(NaN);
```

## X003 Object.values и entries

Группа: Современные возможности вне ES2015. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `[[1,2],[["a",1],["b",2]]]`.

Проверка расширений Object.

```javascript
if(!(typeof Object.entries==="function" && typeof Object.values==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
return [Object.values({a:1,b:2}),Object.entries({a:1,b:2})];
```

## X004 padStart и padEnd

Группа: Современные возможности вне ES2015. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `["007","x.."]`.

Заполнение строк до нужной длины.

```javascript
if(!(typeof String.prototype.padEnd==="function" && typeof String.prototype.padStart==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
return ["7".padStart(3,"0"),"x".padEnd(3,".")];
```

## X005 Object rest и spread

Группа: Современные возможности вне ES2015. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `{"b":2,"c":3}`.

Проверка синтаксиса расширений объектов.

```javascript
var {a,...r}={a:1,b:2};return {...r,c:3};
```

## X006 Promise.finally

Группа: Современные возможности вне ES2015. Режим: async. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `7`.

Отдельная проверка finally без изменения разрешённого значения.

```javascript
if(!(typeof Promise==="function" && typeof Promise.prototype.finally==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
Promise.resolve(7).finally(function(){}).then(function(x){__labActual=x;});
```

## X007 Optional chaining

Группа: Современные возможности вне ES2015. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `undefined`.

Поддержка ?. проверяется независимо от остальных файлов.

```javascript
var o=null;return o?.x;
```

## X008 Nullish coalescing

Группа: Современные возможности вне ES2015. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `[7,8,0,false]`.

Оператор ?? не заменяет 0 и false.

```javascript
return [null??7,undefined??8,0??9,false??10];
```

## X009 BigInt литерал

Группа: Современные возможности вне ES2015. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `"9007199254740993"`.

Точность BigInt не зависит от разрядности EXE.

```javascript
return (9007199254740991n+2n).toString();
```

## X010 Приватное поле класса

Группа: Современные возможности вне ES2015. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `7`.

Наличие обычных class не доказывает поддержку #private.

```javascript
class A{#x=7;get(){return this.#x;}}return new A().get();
```

## X011 Публичное поле класса

Группа: Современные возможности вне ES2015. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `7`.

Отдельная проверка class fields.

```javascript
class A{x=7;}return new A().x;
```

## X012 Array.flat

Группа: Современные возможности вне ES2015. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `[1,2,3]`.

Проверка метода flat.

```javascript
if(!(typeof Array.prototype.flat==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
return [1,[2,[3]]].flat(2);
```

## X013 Object.fromEntries

Группа: Современные возможности вне ES2015. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `{"a":1,"b":2}`.

Обратное преобразование записей в объект.

```javascript
if(!(typeof Object.fromEntries==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
return Object.fromEntries([["a",1],["b",2]]);
```

## X014 Именованные группы RegExp

Группа: Современные возможности вне ES2015. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `"abc"`.

Проверка синтаксиса named capture groups.

```javascript
return /(?<word>[a-z]+)/.exec("abc").groups.word;
```

## X015 Lookbehind RegExp

Группа: Современные возможности вне ES2015. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `true`.

Синтаксис lookbehind может быть неподдержан.

```javascript
return /(?<=a)b/.test("ab");
```

## X016 Intl форматирование

Группа: Современные возможности вне ES2015. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `"1234"`.

Результат зависит от конфигурации Intl в конкретной DLL.

```javascript
if(!(typeof Intl==="object" && typeof Intl.NumberFormat==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
return new Intl.NumberFormat("en-US",{useGrouping:false,maximumFractionDigits:0}).format(1234);
```

## X017 Наличие WebAssembly

Группа: Современные возможности вне ES2015. Режим: value. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `true`.

Проверка поверхности API; выполнение wasm не утверждается.

```javascript
if(!(typeof WebAssembly==="object" && typeof WebAssembly.Module==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
return typeof WebAssembly==="object" && typeof WebAssembly.Module==="function";
```

## X018 Promise.allSettled

Группа: Современные возможности вне ES2015. Режим: async. Класс: feature. Тайм-аут: 10000 мс.

Ожидается: `[{"status":"fulfilled","value":2},{"status":"rejected","reason":"x"}]`.

Выявляет поддержку allSettled.

```javascript
if(!(typeof Promise==="function" && typeof Set==="function" && typeof Promise.all==="function" && typeof Promise.allSettled==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
Promise.allSettled([Promise.resolve(2),Promise.reject("x")]).then(function(x){__labActual=x;});
```

## LOAD01 Сумма первых ста тысяч чисел

Группа: Нагрузка с проверяемым результатом. Режим: value. Класс: core. Тайм-аут: 20000 мс.

Ожидается: `5000050000`.

Проверяет числовой результат; время включает разбор и выполнение, это не чистый benchmark.

```javascript
var s=0;for(var i=1;i<=100000;i++)s+=i;return s;
```

## LOAD02 Пятьдесят тысяч элементов массива

Группа: Нагрузка с проверяемым результатом. Режим: value. Класс: core. Тайм-аут: 20000 мс.

Ожидается: `[50000,0,49999]`.

Проверяется объём, первый и последний элемент.

```javascript
var a=[];for(var i=0;i<50000;i++)a.push(i);return [a.length,a[0],a[49999]];
```

## LOAD03 JSON десяти тысяч объектов

Группа: Нагрузка с проверяемым результатом. Режим: value. Класс: core. Тайм-аут: 20000 мс.

Ожидается: `[10000,9999,"item9999"]`.

Проверяется целостность после сериализации.

```javascript
var a=[];for(var i=0;i<10000;i++)a.push({id:i,n:"item"+i});var b=JSON.parse(JSON.stringify(a));return [b.length,b[9999].id,b[9999].n];
```

## LOAD04 Десять тысяч записей Map

Группа: Нагрузка с проверяемым результатом. Режим: value. Класс: feature. Тайм-аут: 20000 мс.

Ожидается: `[10000,19998]`.

Небольшая функциональная нагрузка на Map.

```javascript
if(!(typeof Map==="function")){var missing=new Error("Required API is absent");missing.name="UnsupportedFeature";throw missing;}
var m=new Map();for(var i=0;i<10000;i++)m.set(i,i*2);return [m.size,m.get(9999)];
```
