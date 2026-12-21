// N006 Некорректная дата
// Некорректная дата имеет NaN в значении времени.
return isNaN(new Date("not-a-date").getTime());
