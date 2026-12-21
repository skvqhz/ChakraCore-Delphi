// A009 some и every
// Включён пограничный случай пустого массива.
return [[1,2,3].some(x=>x>2),[1,2,3].every(x=>x>0),[].every(x=>false)];
