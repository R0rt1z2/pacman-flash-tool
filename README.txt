Nothing Phone 2A / 2A Plus Flashing Tools

This package includes tools for flashing the Nothing Phone 2A / 2A Plus in BROM / Preloader mode without having to rely on the official Flash Tool.

It uses Penumbra (https://github.com/shomykohai/penumbra) as the underlying flashing engine, and provides multiple scripts to make common operations easier.

Please download the latest release from the Downloads/Releases section of the official repository: https://github.com/R0rt1z2/pacman-flash-tool/releases

!!IMPORTANT!! This tool is free and has always been free. If anyone sold this to you, YOU HAVE BEEN SCAMMED!!

============= >> START HERE << =============

Run aio.bat on Windows or aio.sh on Linux. This is the main interface and provides access to all features through a simple menu: reading and writing partitions, flashing the preloader, unlocking or relocking the bootloader, rebooting, and more.

Most users should only need aio.bat / aio.sh. The individual scripts below are provided for advanced users who want to script or automate specific operations.

=============================================

Scripts

antumbra.bat and antumbra.sh are generic wrappers if you want to pass commands manually with your own arguments.

read.bat / read.sh dump a partition to a file, and write.bat / write.sh flash a file to a partition.

seccfg.bat / seccfg.sh handle bootloader unlock or relock.

flash_preloader.bat / flash_preloader.sh flash preloader_raw.img to preloader and preloader_backup, then reboot.

!!!!! WARNING !!!!! On Windows, install MTK Driver Setup first so USB detection works correctly.
If UsbDk is active on your system, uninstall or disable it before using these tools.

Disclaimer

These scripts can permanently change your device. You are responsible for what you flash and for keeping backups.

Use at your own risk. No warranty is provided, and the authors/distributors are not responsible for data loss, boot loops, or hardware damage.

License

No separate license is provided for these wrapper scripts. Do whatever you want with them.

The DA and auth files in this package are proprietary to Nothing Technology Limited and were extracted from the official Nothing Flash Tool.

Penumbra and other bundled third-party components keep their own licensing terms and notices.

See THIRD_PARTY_NOTICES.txt for more information.