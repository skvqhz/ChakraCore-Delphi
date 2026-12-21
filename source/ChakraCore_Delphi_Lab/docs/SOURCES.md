# Источники и происхождение

Пакет с неизменёнными DLL: Microsoft.ChakraCore 1.11.24, Microsoft, 8 декабря 2020 года.

https://www.nuget.org/packages/Microsoft.ChakraCore/1.11.24

https://api.nuget.org/v3-flatcontainer/microsoft.chakracore/1.11.24/microsoft.chakracore.1.11.24.nupkg

Взяты только runtimes/win7-x86/native/ChakraCore.dll и runtimes/win7-x64/native/ChakraCore.dll. Лицензия ChakraCore MIT находится рядом в ChakraCore_LICENSE.txt. SHA256 каждого включённого файла перечислены в корневом HASHES_SHA256.txt.

Объявления JSRT проверены по официальным заголовкам тега v1.11.24:

https://github.com/chakra-core/ChakraCore/blob/v1.11.24/lib/Jsrt/ChakraCommon.h

https://github.com/chakra-core/ChakraCore/blob/v1.11.24/lib/Jsrt/ChakraCommonWindows.h

https://github.com/chakra-core/ChakraCore/blob/v1.11.24/lib/Jsrt/ChakraCore.h

Обзор JSRT и организация Promise:

https://github.com/chakra-core/ChakraCore/wiki/JavaScript-Runtime-(JSRT)-Overview

Совместимость архитектур Windows:

https://learn.microsoft.com/windows/win32/winprog64/running-32-bit-applications

Требования Delphi 13:

https://docwiki.embarcadero.com/RADStudio/Florence/en/Installation_Notes

Исходники Delphi хоста и тестовые сценарии написаны для данного учебного комплекта. Это отдельная расширенная версия прежнего JavaScriptFeaturesDemo.
