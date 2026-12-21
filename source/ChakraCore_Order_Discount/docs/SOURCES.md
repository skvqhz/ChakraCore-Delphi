# Источники и зависимости

Программа и проверочные сценарии подготовлены для данного учебного эксперимента. Используются стандартные модули Delphi и Windows API; сторонние компоненты интерфейса не нужны. Оконный интерфейс создаётся программно.

Библиотеки взяты из Microsoft.ChakraCore 1.11.24:

- https://www.nuget.org/packages/Microsoft.ChakraCore/1.11.24
- `runtimes/win7-x86/native/ChakraCore.dll` → `runtime/Win32/ChakraCore.dll`;
- `runtimes/win7-x64/native/ChakraCore.dll` → `runtime/Win64/ChakraCore.dll`.

Лицензия MIT движка включена в `ChakraCore_LICENSE.txt`. Полное дерево исходников стороннего движка не входит в этот проект: приложены исходники Delphi-хоста, правила JavaScript, тесты и готовые DLL-зависимости.

Обзор JSRT, управление исключениями и функции хоста:

https://github.com/chakra-core/ChakraCore/wiki/JavaScript-Runtime-%28JSRT%29-Overview

Официальные объявления API версии 1.11.24:

https://github.com/chakra-core/ChakraCore/blob/v1.11.24/lib/Jsrt/ChakraCommon.h

https://github.com/chakra-core/ChakraCore/blob/v1.11.24/lib/Jsrt/ChakraCommonWindows.h

Модули `ChakraApi.pas` и `LabSupport.pas` основаны на предшествующем учебном наборе ChakraCore Delphi Lab. Для этого примера добавлена передача строк через `SetGlobalString`, а логика расчёта, окно и проверочный набор оформлены отдельно.
