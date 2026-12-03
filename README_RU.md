# wireless-tools

iwconfig для Windows: беспроводные интерфейсы и подключение к сетям.

| field | value |
|---|---|
| kind | cli |
| version | 0.1.1 |
| category | net |
| bin | `iwconfig` |
| depends | [argp][] [ifname][] |
| license | MIT |

`iwconfig` показывает беспроводные интерфейсы: ESSID, режим, частоту, точку доступа, скорость, сигнал. `iwconfig wlan0 essid name` подключает к известной сети, `iwconfig wlan0 essid off` отключает.

Пакет [banix](https://github.com/slnknrr-dev/banix-system-in-batchfile-for-sysadmin) — Unix-подобного окружения для Windows на batch.

## Установка

```bat
batget install wireless-tools
```

## Состояние

Работает. Код следует второму соглашению о вызове banix; вывод и коды выхода совпадают с первой версией. Каждая команда есть и одним файлом `.bat` в релизе.

## Лицензия

MIT, см. [LICENSE.md](LICENSE.md). English: [README.md](README.md).

[argp]: https://github.com/slnknrr-dev/argp-lib-in-batchfile-for-pm_batget
[ifname]: https://github.com/slnknrr-dev/ifname-lib-in-batchfile-for-pm_batget
