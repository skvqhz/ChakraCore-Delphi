// H006 Архитектура передана хостом
// В отчёте отдельно записывается конкретное значение Win32 или Win64.
return typeof __hostArchitecture==="string" && (__hostPointerBits===32||__hostPointerBits===64);
