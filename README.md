# Matra Alice 4K inside FPGA

Emulation of the **Matra Alice** home computer in its basic 4 KB version
(1983) on a Digilent **Basys 3** board (AMD Artix-7 XC7A35T). Developer:
**D. Laurens**.

## The project

The Alice is the French version of the Tandy TRS-80 MC-10, sold by Matra and
Hachette. It is built around a Motorola **MC6803** microcontroller and the
**Motorola MC6847 VDG** (video display generator), with 8 KB of ROM holding
Microsoft MICROCOLOR BASIC and 4 KB of RAM shared between the screen and the
programs. The machine is entirely described in VHDL and runs on a single FPGA
board: the MC6803 with its internal RAM, ports, timer and serial interface,
the MC6847, 4 KB of dual-port video and system RAM, a 16 KB memory extension,
the system ROM, the keyboard matrix fed by a PS/2 keyboard, the sound output
and a serial link that replaces the tape recorder.

The emulation reuses two cores of the author's other machines, unchanged: the
MC6803 and the keyboard of the
[Alice 32 emulation](https://github.com/orpigame/Alice32-inside-FPGA), and the
MC6847 of the [Dragon 32](https://github.com/orpigame/Dragon32-inside-FPGA) and
[VZ200](https://github.com/orpigame/VZ200-inside-FPGA) emulations. The MC6847
produces a **VGA 640 x 480 at 60 Hz** picture.

The bitstream contains the MICROCOLOR BASIC 1.0 ROM and has been checked on
the Basys 3 board; programs in tape format (`.k7`) are loaded from the PC with
**K7TapeRecorder**.

> **ROMs not included.** The Alice system ROM, the monitor ROM and the MC6847
> character ROM are **not distributed** in this repository. The project cannot
> be rebuilt without them. See [ROMs not included](#roms-not-included) below.

## Documentation

The operation of the emulation is described in detail (architecture, clocks,
memory map, the $BFFF register, all the modes of the MC6847 and the way it
addresses the video RAM, colours, keyboard matrix and its scanning by the
MC6803 ports, tape over the serial interface of the MC6803 and the ROM changes,
timing constraints and verification, differences from the original machine,
known limitations) on the documentation website:
https://orpigame.github.io/Alice4K-inside-FPGA/ (folder `docs/`).

## Repository content

```
Alice4K/
  sources/
    Top_Level.vhd          Top level of the Alice: $BFFF register, connections
    AddressDecoder.vhd     Memory map, data multiplexer
    ClockGen.vhd           Clock generation (MMCM): 100 MHz -> 50 MHz
    CPU_Internal_Clock.vhd MC6803 E clock: 50 MHz -> 1 MHz
    RAM_ALICE4K.VHD        16 KB extension RAM, $5000-$8FFF
    SHARED_DPRAM.VHD       4 KB dual-port video and system RAM, $4000-$4FFF
    define.vhd             Common constants
  CmodA7_Master.xdc        Pin and clock constraints for the Basys 3
  SIMU/Top_level_Tb.vhd    Simulation test bench
  SIMU/*.wcfg              Simulation waveform configuration
VHDL core/
  MC6800/                  MC6803-compatible microcontroller (CPU, timer,
                           I/O ports, serial interface, internal RAM)
  MC6847/                  MC6847 VDG (VGA output)
  PS2/                     PS/2 keyboard interface and Alice keyboard matrix
bitstream/
  Alice4K.bit              Ready-to-load bitstream for the Basys 3
tools/
  K7TapeRecorder/          Tape loading tool for Windows (K7TapeRecorder.exe)
docs/
  index.html, figures/     Documentation of the emulation (GitHub Pages)
  images/                  Pictures of this presentation
```

## Project history

* **2015: the first Alice.** The address decoder and the processor clock date
  from March 2015; by May 2015 the machine runs the games of the period (see
  [Games](#games)).
* **2016 and 2017: the rework.** The top level is rewritten in November 2016,
  and the ROMs and memories are regenerated in December 2017 with the
  author's BRAMGenerator tool.
* **November 2026: review.** The Alice takes the MC6803 and keyboard cores
  reviewed for the Alice 32 and the MC6847 core reviewed and validated for the
  Dragon 32 (reverse-video text, upward counting, no reset latches). The
  timing constraints are completed (generated CPU and VGA clocks), the test
  bench is repaired, and the machine is rebuilt with Vivado 2024.1 for the
  Basys 3.

## Features

* **MC6803 microcontroller** at 1 MHz (E clock, 50 MHz / 50), with its
  128 bytes of internal RAM, its two I/O ports, its timer and its serial
  interface.
* **MC6847 VDG** with all its modes, as on the Alice: 32 x 16 text with
  reverse video, semigraphics 4 and 6, and the graphics modes CG1 to RG6. Each
  VDG dot becomes 2 x 2 VGA pixels: the 256 x 192 picture is shown as a
  centred 512 x 384 window, with the border colour of the mode.
* **Dual-port video RAM**: the processor and the VDG never compete for the
  memory, so the picture has no interference.
* **Memory**: 8 KB MICROCOLOR BASIC ROM ($E000-$FFFF), 4 KB of video and
  system RAM ($4000-$4FFF), 16 KB of extension RAM ($5000-$8FFF) and a
  512-byte debugging monitor ROM ($9000-$91FF).
* **$BFFF register**: on write, VDG mode (A/G, GM2-GM0, INT/EXT), colour set
  (CSS) and sound bit; on read, the keyboard lines.
* **PS/2 keyboard** translated into the Alice keyboard matrix (AZERTY layout,
  see [Keyboard](#ps2-keyboard-pmod-jc)).
* **Sound**: bit 7 of $BFFF on one pin for a buzzer.
* **Tape loading over the USB serial link**: the tape routines of the ROM use
  the serial interface of the MC6803, and `.k7` files are sent from the PC with
  **K7TapeRecorder** (`tools/K7TapeRecorder/`).

## Target board: Digilent Basys 3

| Item | Characteristics |
|---|---|
| FPGA | AMD (Xilinx) **Artix-7 XC7A35T-1CPG236C** |
| Resources | 33,280 logic cells, 1,800 Kb of block RAM (50 x 36 Kb BRAM), 90 DSP slices, 5 clock management tiles |
| Board clock | 100 MHz oscillator (pin W5) |
| Internal clocks | 50 MHz system clock (MMCM); 25 MHz VGA pixel clock; 1 MHz for the MC6803 |
| Resources used | 1,184 LUTs (6 %), 477 registers, 7.5 BRAM tiles (15 %), 1 MMCM |
| Power and programming | Micro-USB port, which also provides the serial link with the PC |
| Development tool | AMD Vivado 2024.1 |

The constraints file keeps the name `CmodA7_Master.xdc`, but its pins are
those of the **Basys 3**.

## Connectors used

![Basys 3 board and Alice 4K connections](docs/images/basys3_connections.png)

*Schematic view of the board (not to scale) with the buzzer, the PS/2 module,
the VGA monitor, the PC link and the reset button.*

### Summary

| Connector | Board pin | FPGA pin | Signal | Function |
|---|---|---|---|---|
| Pmod **JA** | JA1 | J1 | `TONE` | Buzzer |
| Pmod **JA** | JA5 or JA11 | — | GND | Buzzer ground |
| Pmod **JA** | JA2, JA3, JA4 | L2, J2, G2 | `PORTB[0..2]` | Bits 0 to 2 of port 2 of the MC6803 (leave unconnected) |
| Pmod **JC** | JC1 | K17 | `Ps2_Data` | PS/2 keyboard data |
| Pmod **JC** | JC3 | N17 | `Ps2_Clk` | PS/2 keyboard clock |
| Pmod **JC** | JC5 / JC6 | — | GND / VCC 3.3 V | PS/2 module supply |
| **BTNC** push button (centre) | — | U18 | `Reset` | Reset |
| **VGA** | — | see below | `rgb`, `VGA_HSYNC_n`, `VGA_VSYNC_n` | Monitor |
| **Micro-USB** (USB-UART bridge) | — | A18 / B18 | `PORTB[4]` / `PORTB[3]` | Tape loading from the PC |
| Clock | — | W5 | `Clk` | 100 MHz |

On the Basys 3 Pmod connectors, pins 1 to 6 form one row and pins 7 to 12 the
other; in each row, pin 5 (or 11) is ground and pin 6 (or 12) is 3.3 V.

### Buzzer (Pmod JA)

Sound is output on pin **JA1** (FPGA pin J1), at 3.3 V logic level. The buzzer
is connected between JA1 and a ground pin of the same connector (JA5 or JA11).
The processor drives this signal directly, with bit 7 of the $BFFF register.

Pins JA2 to JA4 carry bits 0 to 2 of port 2 of the MC6803. JA3 (bit 1) is
driven by the keyboard emulation whenever the processor reads: nothing must
be connected to these three pins.

### PS/2 keyboard (Pmod JC)

The keyboard is connected through a **PS/2 Pmod module** (mini-DIN socket to
I/O pins) plugged into pins **JC1 to JC6**, with the FPGA internal pull-ups
enabled on both lines. The keys are decoded by position for a French
**AZERTY** keyboard, which is the layout of the Alice: the key marked A gives
the A of the Alice, and the top row gives the digits without Shift. Special
keys of the Alice:

| Alice key | PC key (AZERTY) |
|---|---|
| ENTER | Enter |
| SHIFT | Left Shift |
| CTRL | Left Ctrl |
| BREAK | Esc |
| @ | $ (right of ^) |

The decoder keeps one key at a time, besides SHIFT, CTRL and BREAK. While the
BASIC polls the keyboard, a key is forgotten 20 ms after it is pressed, so
that one keystroke gives one character; in games, a key stays pressed until it
is released. The full matrix is given in the documentation.

### Reset

The **centre push button (BTNC, pin U18)** resets the processor, the keyboard
and the $BFFF register. The other buttons are not used.

### VGA output

The picture is **VGA, 640 x 480 at 60 Hz** (25 MHz pixel clock, 31.25 kHz
line rate, negative sync pulses).

| Signal | FPGA pins |
|---|---|
| Red (4 bits) | G19, H19, J19, **N19** |
| Green (4 bits) | G17, J17, H17, **D17** |
| Blue (4 bits) | N18, L18, K18, **J18** |
| Horizontal sync | P19 |
| Vertical sync | R19 |

The VDG produces one bit per colour: it is carried by the most significant
bit of each component (in bold). The three other bits are held at 1, so a
component that is off is at 7/15 of full scale.

### Serial link (micro-USB)

The micro-USB port includes a USB-UART bridge, used to replace the tape
recorder. The two lines are bits 3 and 4 of port 2 of the MC6803, that is its
internal serial interface; the tape routines of the ROM use it, and programs
in `.k7` format are loaded with `CLOAD` or `CLOADM` and saved with `CSAVE`.

* Pin A18: transmit (FPGA to PC).
* Pin B18: receive (PC to FPGA).

## Tape loading software: K7TapeRecorder

**K7TapeRecorder** is a Windows application written by D. Laurens (in Delphi).
The executable is in [`tools/K7TapeRecorder/K7TapeRecorder.exe`](tools/K7TapeRecorder/).
The PC plays the part of the cassette, and the programs travel over the USB
serial link of the board. For the Alice, it reads tapes in **`.k7`** format.
The same tool serves the author's other FPGA emulations; the machine is
chosen with the file type of the open dialog.

### How it works

![K7TapeRecorder window](docs/images/k7taperecorder.png)

*K7TapeRecorder ready to send an Alice tape on COM9: one line per file of the
tape, with the information read in its header; each click on Next file sends
the next one.*

The window has three menus: **File**, **Port COM** and **About**.

1. **Port COM**: select the serial port of the board. The menu lists the
   ports present on the PC.
2. **File > Open**: choose a tape file (`.k7`). The tool analyses it, splits it
   into blocks (header block, then data blocks) and lists them in the window.
3. On the Alice, start the load command (`CLOAD` or `CLOADM`).
4. Click **Next file** to send each block. A progress bar follows the
   transfer.
5. **File > Save** does the opposite: it receives a program saved by the
   machine (`CSAVE`) and writes it to a file on the PC.
6. **File > Analyze** shows the content of a tape file without sending it.

The transfer is protected by a byte-level handshake: the machine requests
each byte by sending `$AA`, and the tool sends the next byte only when it
receives this request. No byte is lost, whatever the speed of the emulated
machine and of its loading routine.

Serial settings: **115,200 baud, 8 data bits, no parity, 2 stop bits**.

### Serial port setting on the PC: latency timer

The USB-UART bridge of the Basys 3 (FTDI) buffers the received data and only
forwards it to the PC after a delay, the **latency timer**, which is 16 ms by
default. Since K7TapeRecorder waits for the `$AA` request before each byte,
every byte pays this delay, and the transfer becomes very slow.

Set the latency timer to **1 ms**:

1. Open the **Device Manager**, then **Ports (COM & LPT)**.
2. Open the properties of the **USB Serial Port (COMx)** of the board.
3. In **Port Settings**, click **Advanced...**.
4. In **BM Options**, set **Latency Timer (msec)** to **1**, then confirm.

The setting is stored by Windows for this COM port and only has to be done
once.

## ROMs not included

The following files contain ROM contents. They are **not distributed** and
are ignored by Git (`.gitignore`). To rebuild the project, provide them
yourself at these locations, with these entities:

| File | Entity | Ports | Content |
|---|---|---|---|
| `Alice4K/sources/ROM_ALICE4k.vhd` | `ROM` | `CLK`, `ADDR[12:0]`, `DO[7:0]` | Alice MICROCOLOR BASIC 1.0 ROM, $E000-$FFFF (8 KB), with the tape routines redirected to the serial interface |
| `Alice4K/sources/ROM_MONITOR.VHD` | `ROM_MONITOR` | `CLK`, `ADDR[8:0]`, `DATA[7:0]` | Monitor ROM, $9000-$91FF (512 bytes) |
| `VHDL core/MC6847/VDU_ROM.VHD` | `VDU_ROM` | `CLK`, `ADDR[8:0]`, `DATA[7:0]` | MC6847 character generator: 64 characters x 8 rows |

All three have synchronous reads (one clock cycle of latency).

The system ROM used by the bitstream is the MICROCOLOR BASIC 1.0 ROM whose
tape routines exchange whole bytes with the serial interface of the MC6803
instead of bits on port 2: byte write at $FD03, byte read at $FF14 with the
`$AA` request. The monitor ROM holds a small routine that reads or writes a
block of memory over the serial link (a debugging aid). Both are described in
the documentation.

## Building

1. Create an AMD Vivado project for the part **xc7a35tcpg236-1**.
2. Add all the VHDL files of `Alice4K/sources` and `VHDL core`, plus the three
   ROM files listed above. The memories use the `BRAM_SINGLE_MACRO` and
   `BRAM_TDP_MACRO` primitives of the Xilinx `UNIMACRO` library.
3. Add the constraints file `Alice4K/CmodA7_Master.xdc`. Besides the pins, it
   declares the generated clocks `vga_clk` (VDG pixel clock) and `cpu_clk`
   (MC6803 clock), so that all the paths between clock domains are timed.
4. Set `Top_Level` as the top module, then generate the bitstream.

## Using the bitstream

Load `bitstream/Alice4K.bit` with the Vivado Hardware Manager, with the VGA
monitor, the PS/2 keyboard and the buzzer connected as described above.
Programs in tape format (`.k7`) are loaded from the PC with **K7TapeRecorder**
(`CLOAD` or `CLOADM` on the Alice).

## Games

![Alice 4K: Flagon Bird](docs/images/alice4k_1_flagon_bird.jpg)

*Flagon Bird, title screen in a colour graphics mode.*

![Alice 4K: Space Assault](docs/images/alice4k_2_space_assault.jpg)

*Space Assault.*

Both photos were taken in May 2015, on an earlier version of the emulation.

## Third-party code

`VHDL core/MC6800/cpu01.vhd` is derived from the 6801 core by John E. Kent
(OpenCores, 2002), distributed under the **GNU General Public License**. Its
header and license notice are kept unchanged.

## License

Copyright D. Laurens, except the third-party code above, which keeps its own
license. See `LICENSE` (CERN-OHL-S v2).

The same MC6803 core drives the **Alice 32** emulation
([Alice32-inside-FPGA](https://github.com/orpigame/Alice32-inside-FPGA)), and
the same MC6847 core the **Dragon 32** and **VZ200** emulations. The other
machines of the project are listed in
[FPGA-Emulator](https://github.com/orpigame/FPGA-Emulator).
