#!/bin/bash

# По сравнению с run_0.sh здесь добавлена команда сборки ядра и новая опция QEMU ( -kernel kernel.elf)

set -xue

# Путь к файлу QEMU
QEMU=qemu-system-riscv32

# Путь к clang и флагам компилятора
CC=clang

# -std=c11	                    Версия стандарта C11.
# -O2	                        Оптимизация для генерации эффективного машинного кода.
# -g3	                        Генерировать максимальный объем отладочной информации.
# -Wall	                        Включить важные предупреждения.
# -Wextra	                    Включить дополнительные предупреждения.
# --target=riscv32-unknown-elf	Компиляция для 32-битного RISC-V.
# -ffreestanding	            Не использовать стандартную библиотеку хост-среды
# -fno-stack-protector	        Отключите ненужную защиту стека , чтобы избежать 
#                               непредвиденного поведения при манипулировании стеком
# -nostdlib	                    Не подключать стандартную библиотеку.
CFLAGS="-std=c11 -O2 -g3 -Wall -Wextra --target=riscv32-unknown-elf -fno-stack-protector -ffreestanding -nostdlib"

# Сборка ядра
# -Wl,означает передачу параметров компоновщику вместо компилятора C
# -Wl,-Tkernel.ld	            Скрипт компоновщика.
# -Wl,-Map=kernel.map	        Вывести файл карты (результат распределения компоновщика).
$CC $CFLAGS -Wl,-Tkernel.ld -Wl,-Map=kernel.map -o kernel.elf kernel.c

# Старт QEMU
# -machine virt: Запустить virt машину. Вы можете проверить другие поддерживаемые машины с помощью этой -machine '?' опции.
# -bios default: Используйте прошивку по умолчанию (в данном случае OpenSBI).
# -nographic: Запустить QEMU без окна графического интерфейса.
# -serial mon:stdio: Подключите стандартный порт ввода/вывода QEMU к последовательному порту виртуальной машины. Указание mon:позволяет переключиться на монитор QEMU, нажав Ctrl+, Aа затем C.
# --no-reboot: Если виртуальная машина аварийно завершает работу, остановите эмулятор без перезагрузки (полезно для отладки).

$QEMU -machine virt -bios default -nographic -serial mon:stdio --no-reboot \
    -kernel kernel.elf

# Нажмите Ctrl+a, а затем c — для перехода в консоль отладки QEMU (монитор QEMU). 
# Выйти из QEMU можно q командой в мониторе

# Ctrl+a h    print this help
# Ctrl+a x    exit emulator
# Ctrl+a s    save disk data back to file (if -snapshot)
# Ctrl+a t    toggle console timestamps
# Ctrl+a b    send break (magic sysrq)
# Ctrl+a c    switch between console and monitor
# Ctrl+a Ctrl+a  sends Ctrl+a

# ilya@FL:~/os$ qemu-system-riscv32 -machine '?'
# Supported machines are:
# none                 empty machine
# opentitan            RISC-V Board compatible with OpenTitan
# sifive_e             RISC-V Board compatible with SiFive E SDK
# sifive_u             RISC-V Board compatible with SiFive U SDK
# spike                RISC-V Spike board (default)
# virt                 RISC-V VirtIO board
