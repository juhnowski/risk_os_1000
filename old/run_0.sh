#!/bin/bash

# Скрипт запускает BIOS, больше эта версия ничего не делает
set -xue

# Путь к файлу QEMU
QEMU=qemu-system-riscv32

# Старт QEMU
$QEMU -machine virt -bios default -nographic -serial mon:stdio --no-reboot

# -machine virt: Запустить virtмашину. Вы можете проверить другие поддерживаемые машины с помощью этой -machine '?'опции.
# -bios default: Используйте прошивку по умолчанию (в данном случае OpenSBI).
# -nographic: Запустить QEMU без окна графического интерфейса.
# -serial mon:stdio: Подключите стандартный порт ввода/вывода QEMU к последовательному порту виртуальной машины. Указание mon:позволяет переключиться на монитор QEMU, нажав Ctrl+, Aа затем C.
# --no-reboot: Если виртуальная машина аварийно завершает работу, остановите эмулятор без перезагрузки (полезно для отладки).

# Нажмите Ctrl+a, а затем c — для перехода в консоль отладки QEMU (монитор QEMU). 
# Выйти из QEMU можно q командой в мониторе

# Ctrl+a h    print this help
# Ctrl+a x    exit emulator
# Ctrl+a s    save disk data back to file (if -snapshot)
# Ctrl+a t    toggle console timestamps
# Ctrl+a b    send break (magic sysrq)
# Ctrl+a c    switch between console and monitor
# Ctrl+a Ctrl+a  sends Ctrl+a

