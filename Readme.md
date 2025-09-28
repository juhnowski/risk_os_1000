# Запуск 
```
./run.sh
```
Нажмите ```Ctrl+A```, а затем C— для перехода в консоль отладки QEMU (монитор QEMU). 

Выйти из QEMU можно qкомандой в мониторе.
C-a h    print this help
C-a x    exit emulator
C-a s    save disk data back to file (if -snapshot)
C-a t    toggle console timestamps
C-a b    send break (magic sysrq)
C-a c    switch between console and monitor
C-a C-a  sends C-a

# Стоп
Если вы хотите временно остановить эмуляцию, вы можете использовать ```stop``` команду в мониторе QEMU:
```
(qemu) stop
(qemu) info registers
(qemu) cont
```

# kernel.ld - Скрипт компоновщика
Определяет структуру памяти исполняемых файлов. На основе этой структуры компановщик назначает адреса памяти функциям и переменным.

- Функция точки входа ```ENTRY(boot)```
- Базовый адрес ```0x80200000```
- Раздел ```.text.boot``` всегда размещается в начале.
- Разделы размещены в следующем порядке:  
    - ```text:``` - код программы, 
    - ```.rodata``` - постоянные данные, доступные только для чтения, 
    - ```.data``` - данные для чтения/записи,
    - ```.bss```- данные для чтения/записи с начальным значением, равным нулю.
- Стек ядра идет после ```.bss``` раздела и его размер составляет 128 КБ.

# kernel.c - Минимальное ядро
## Отладка

Получить дополнительную информацию о регистрах
```
Ctrl+a c 
info registers
```
pc - Адрес инструкции, которая должна быть выполнена (Program Counter)
```
CPU#0
 V      =   0
 pc       80200048
 mhartid  00000000
 mstatus  80006080
 mstatush 00000000
 hstatus  00000000
 vsstatus 00000000
 mip      00000000
 mie      00000008
 mideleg  00001666
 hideleg  00000000
 medeleg  00f0b509
 hedeleg  00000000
 mtvec    80000530
 stvec    80200000
 vstvec   00000000
 mepc     80200000
 sepc     00000000
 vsepc    00000000
 mcause   00000003
 scause   00000000
 vscause  00000000
 mtval    8000c274
 stval    00000000
 htval    00000000
 mtval2   00000000
 mscratch 80033000
 sscratch 00000000
 satp     00000000
 x0/zero  00000000 x1/ra    8000a084 x2/sp    8022004c x3/gp    00000000
 x4/tp    80033000 x5/t0    00000001 x6/t1    00000002 x7/t2    00000000
 x8/s0    80032f50 x9/s1    00000001 x10/a0   8020004c x11/a1   8020004c
 x12/a2   00000000 x13/a3   00000019 x14/a4   00000000 x15/a5   00000001
 x16/a6   00000001 x17/a7   00000005 x18/s2   80200000 x19/s3   00000000
 x20/s4   87e00000 x21/s5   00000000 x22/s6   80006800 x23/s7   8001c020
 x24/s8   00002000 x25/s9   8002b4e4 x26/s10  00000000 x27/s11  00000000
 x28/t3   616d6569 x29/t4   8001a5a1 x30/t5   00000060 x31/t6   00000000
 fcsr     00000000
 f0/ft0   ffffffff00000000 f1/ft1   ffffffff00000000 f2/ft2   ffffffff00000000 f3/ft3   ffffffff00000000
 f4/ft4   ffffffff00000000 f5/ft5   ffffffff00000000 f6/ft6   ffffffff00000000 f7/ft7   ffffffff00000000
 f8/fs0   ffffffff00000000 f9/fs1   ffffffff00000000 f10/fa0  ffffffff00000000 f11/fa1  ffffffff00000000
 f12/fa2  ffffffff00000000 f13/fa3  ffffffff00000000 f14/fa4  ffffffff00000000 f15/fa5  ffffffff00000000
 f16/fa6  ffffffff00000000 f17/fa7  ffffffff00000000 f18/fs2  ffffffff00000000 f19/fs3  ffffffff00000000
 f20/fs4  ffffffff00000000 f21/fs5  ffffffff00000000 f22/fs6  ffffffff00000000 f23/fs7  ffffffff00000000
 f24/fs8  ffffffff00000000 f25/fs9  ffffffff00000000 f26/fs10 ffffffff00000000 f27/fs11 ffffffff00000000
 f28/ft8  ffffffff00000000 f29/ft9  ffffffff00000000 f30/ft10 ffffffff00000000 f31/ft11 ffffffff00000000
(qemu) 

 ```
 Воспользуемся дизассемблером, чтобы определить конкретную строку кода
 ```bash
 llvm-objdump -d kernel.elf
 ```
 Вывод:
 ```
 Disassembly of section .text:

80200000 <boot>:
80200000: 80220537     	lui	a0, 0x80220
80200004: 04c50513     	addi	a0, a0, 0x4c
80200008: 812a         	mv	sp, a0
8020000a: 01a0006f     	j	0x80200024 <kernel_main>

8020000e <memset>:
8020000e: ca11         	beqz	a2, 0x80200022 <memset+0x14>
80200010: 962a         	add	a2, a2, a0
80200012: 86aa         	mv	a3, a0
80200014: 00168713     	addi	a4, a3, 0x1
80200018: 00b68023     	sb	a1, 0x0(a3)
8020001c: 86ba         	mv	a3, a4
8020001e: fec71be3     	bne	a4, a2, 0x80200014 <memset+0x6>
80200022: 8082         	ret

80200024 <kernel_main>:
80200024: 802005b7     	lui	a1, 0x80200
80200028: 04c58593     	addi	a1, a1, 0x4c
8020002c: 80200537     	lui	a0, 0x80200
80200030: 04c50513     	addi	a0, a0, 0x4c
80200034: 40b50633     	sub	a2, a0, a1
80200038: ca01         	beqz	a2, 0x80200048 <kernel_main+0x24>
8020003a: 00158613     	addi	a2, a1, 0x1
8020003e: 00058023     	sb	zero, 0x0(a1)
80200042: 85b2         	mv	a1, a2
80200044: fea61be3     	bne	a2, a0, 0x8020003a <kernel_main+0x16>
80200048: a001         	j	0x80200048 <kernel_main+0x24>
```
Каждая строка соответствует инструкции. Каждый столбец представляет:
- Адрес инструкции.
- Шестнадцатеричный дамп машинного кода.
- Инструкция на ассемблере.

Проверяем, что указатель стека (регистр ```sp```) установлен в значение ```__stack_top``` определенное в скрипте линкера. 

Дамп регистра показывает 
```
x2/sp    8022004c
```

Смотрим в ```kernel.map``` куда линкер поместил ```__stack_top```
```bash
8022004c 8022004c        0     1 __stack_top = .
```

Проверим адреса функций/переменных
```bash
llvm-nm kernel.elf
8020004c B __bss
8020004c B __bss_end
8022004c B __stack_top
80200000 T boot
80200024 T kernel_main
8020000e T memset
```


