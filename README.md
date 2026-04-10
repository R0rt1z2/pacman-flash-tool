# Nothing Phone 2A / 2A Plus Flashing Tools

This package includes tools for flashing the Nothing Phone 2A / 2A Plus in BROM / Preloader mode without having to rely on the official Flash Tool.

It uses [Penumbra](https://github.com/shomykohai/penumbra) as the underlying flashing engine, and provides multiple scripts to make common operations easier.

**Please download the latest release from the [Downloads/Releases](https://github.com/R0rt1z2/pacman-flash-tool/releases) section of this repository.**

> [!IMPORTANT]
> This tool is free and has always been free. If anyone sold this to you, **YOU HAVE BEEN SCAMMED!**

## Start Here

> [!WARNING]
> On Windows, install MTK Driver Setup first so USB detection works correctly.
> If UsbDk is active on your system, uninstall or disable it before using these tools.

Run `aio.bat` on Windows or `aio.sh` on Linux. This is the main interface and provides access to all features through a simple menu.

## Disclaimer

These scripts can permanently change your device. You are responsible for what you flash and for keeping backups.

Use at your own risk. No warranty is provided, and the authors/distributors are not responsible for data loss, boot loops, or hardware damage.

> [!NOTE]
> The included Preloaders were extracted from NothingOS 4 beta firmware for the Nothing Phone 2A and 2A Plus respectively.
> 
> They are provided for convenience, as they are required for use with [fenrir](https://github.com/R0rt1z2/fenrir) on NothingOS 4.

## License

No separate license is provided for these wrapper scripts. Do whatever you want with them.

The DA and auth files in this package are proprietary to Nothing Technology Limited and were extracted from the official Nothing Flash Tool.

Penumbra and other bundled third-party components keep their own licensing terms and notices.

See [`THIRD_PARTY_NOTICES.txt`](THIRD_PARTY_NOTICES.txt) for more information.