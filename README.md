# wireless-tools

iwconfig for Windows: show wireless interfaces and join networks.

| field | value |
|---|---|
| kind | cli |
| version | 0.1.0 |
| category | net |
| bin | `iwconfig` |
| depends | [argp][] [ifname][] |
| license | MIT |

`iwconfig` shows wireless interfaces: ESSID, mode, frequency, access point, bit rate, signal. `iwconfig wlan0 essid name` joins a known network, `iwconfig wlan0 essid off` disconnects.

A package of [banix](https://github.com/slnknrr-dev/banix-system-in-batchfile-for-sysadmin), a Unix-like userland for Windows written in batch.

## Install

```bat
batget install wireless-tools
```

## Status

Works. The code follows the second banix calling convention; output and exit codes match the first version. Every command also comes as one `.bat` file in the release.

## License

MIT, see [LICENSE.md](LICENSE.md). По-русски: [README_RU.md](README_RU.md).

[argp]: https://github.com/slnknrr-dev/argp-lib-in-batchfile-for-pm_batget
[ifname]: https://github.com/slnknrr-dev/ifname-lib-in-batchfile-for-pm_batget
