// O009 Прототип
// Унаследованное поле отличается от собственного.
var p={x:3};var o=Object.create(p);o.y=4;return [o.x,o.hasOwnProperty("x"),Object.keys(o)];
