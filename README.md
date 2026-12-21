# ChakraCore и Delphi XE5

Проект показывает, как выполнять JavaScript в приложении Delphi через библиотеку ChakraCore 1.11.24. В **ChakraLab** проверяются возможности языка и взаимодействие с Delphi. В **DiscountDemo** правило скидки хранится в [отдельном JavaScript-файле](source/ChakraCore_Order_Discount/scripts/pricing.js), который можно менять без пересборки приложения.

## Практические работы

| Работа | Содержание |
| --- | --- |
| [№ 4. Настройка среды исполнения](https://github.com/skvqhz/ChakraCore-Delphi/tree/practice-04) | Подготовка Windows 7 SP1 x64, подключение DLL, сборка для Win32 и Win64 |
| [№ 5. Методика настройки](https://github.com/skvqhz/ChakraCore-Delphi/tree/practice-05) | Настройка JSRT, запуск тестов и изменение правила скидки |
| [№ 6. Результаты](https://github.com/skvqhz/ChakraCore-Delphi/tree/practice-06) | Сравнение платформ, ограничения движка и восстановление после ошибок |

Каждая ссылка открывает ветку с соответствующим отчётом. Для чтения без подключения к сети скачайте нужную ветку целиком, распакуйте архив и откройте `report.html`.

## Итоги проверок

| Набор | Win32 | Win64 |
| --- | --- | --- |
| [ChakraLab, 177 сценариев](source/ChakraCore_Delphi_Lab/tests/manifest.tsv) | 165 PASS, 12 UNSUPPORTED | 165 PASS, 12 UNSUPPORTED |
| [DiscountDemo, 30 проверок](source/ChakraCore_Order_Discount/tests/manifest.tsv) | 30 PASS, 0 FAIL | 30 PASS, 0 FAIL |

В ChakraLab статус `UNSUPPORTED` присвоен 12 сценариям, в которых использованы недоступные в этой сборке конструкции и методы JavaScript. В DiscountDemo приведены итоги после исправления обработчика исключений.

В обеих сборках DiscountDemo для заказа на 6000,00 изменение скидки с 10% до 20% снизило сумму к оплате с 5400,00 до 4800,00. В каждой паре расчётов контрольная сумма EXE осталась прежней.

## Сборка и запуск

1. Распакуйте проект, сохранив структуру каталогов. В `runtime/Win32` и `runtime/Win64` каждого проекта уже есть соответствующие библиотеки ChakraCore.
2. В Delphi XE5 Update 2 откройте [ChakraLab.dproj](source/ChakraCore_Delphi_Lab/ChakraLab.dproj) или [DiscountDemo.dproj](source/ChakraCore_Order_Discount/DiscountDemo.dproj).
3. В **Project Manager → Target Platforms** выберите **32-bit Windows** или **64-bit Windows** и выполните **Project → Build**.
4. В папке выбранного проекта запустите `Run_Win32.bat` или `Run_Win64.bat`. В DiscountDemo для запуска полного набора нажмите **Все 30 тестов**.

Подробные инструкции приведены в [описании ChakraLab](source/ChakraCore_Delphi_Lab/README_RU.md) и [описании DiscountDemo](source/ChakraCore_Order_Discount/README_RU.md).

## Материалы запусков

- [Скриншоты сборки и проверок](images/README.md)
- [Подробный журнал ChakraLab для Win32](evidence/Win32_report.txt)
- [Перечень снимков DiscountDemo и их контрольные суммы](evidence/practice_screenshots_index.tsv)
