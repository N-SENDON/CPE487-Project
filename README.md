# FPGA Slot Machine

**CPE 487 — Digital Systems Design | Stevens Institute of Technology | Fall 2026**

Nicolás Sendón | Soham Panigrahi | Affan Vanees

![HDL](https://img.shields.io/badge/Language-Verilog%20%26%20SystemVerilog-blue)
![FPGA](https://img.shields.io/badge/Board-Nexys_A7--100T-orange)
![Vivado](https://img.shields.io/badge/Software-Vivado-green)

## 1. Project Overview

This project implements an interactive four-reel slot machine using
Verilog and SystemVerilog on the Digilent Nexys A7-100T FPGA.

The system builds upon Ryan Yeo's original Basys 3 slot machine and
introduces VGA graphics, adjustable wagers, adaptive winning
probabilities, and improved credit management.

### Gameplay

- The player begins with 100 virtual credits.
- Two onboard switches select the wager.
- Pressing the spin button deducts the wager and begins reel animation.
- Four reels display cherries, bells, diamonds, or lucky sevens.
- Reels stop sequentially over approximately three seconds.
- Matching symbols award credits according to the payout table.
- The seven-segment display shows remaining credits and selected wager.
- Spins are disabled during active rounds or when credits are insufficient.
- The reset button restores the initial game state.

### Payout Table

| Combination | Payout |
|---|---:|
| No qualifying match | 0× bet |
| Three matching symbols | 2× bet |
| Four matching symbols | 5× bet |
| Four lucky sevens | 20× bet |

The wager is stored at the beginning of each round, preventing changes
to the switches during a spin from affecting the payout.

### Adaptive Winning Probability

| Consecutive Losses | Win Probability |
|---:|---:|
| 0 | 23% |
| 1 | 27% |
| 2 | 31% |
| 3 | 35% |
| 4 | 39% |
| 5 | 43% |
| 6+ | 44% |

The probability increases following consecutive losses and resets
to 23% after a win.

The theoretical long-term winning probability is approximately
30.07%, assuming independent uniform random samples.

### System Block Diagram

![System Block Diagram](487_block.png)

### Finite State Machine

| State | Function |
|---|---|
| IDLE | Wait for a valid spin request |
| SPINNING | Animate and sequentially stop reels |
| EVALUATE | Calculate payout and update loss streak |
| RESULT | Display outcome and await next spin |

![Finite State Machine](487_FSM.png)

### Reel Timing

| Reel | Stop Time |
|---|---:|
| Reel 1 | 1.5 seconds |
| Reel 2 | 2.0 seconds |
| Reel 3 | 2.5 seconds |
| Reel 4 | 3.0 seconds |

## 2. Hardware Requirements and Interfaces

### Hardware Requirements

- Digilent Nexys A7-100T FPGA
- VGA-compatible monitor
- VGA cable
- USB programming cable
- AMD Vivado Design Suite

### FPGA Inputs and Outputs

| Signal | Direction | Purpose |
|---|---|---|
| clk | Input | 100 MHz system clock |
| btnD | Input | Spin button |
| btnR | Input | Reset button |
| sw[1:0] | Input | Wager selection |
| seg[6:0] | Output | Seven-segment decoding |
| an[7:0] | Output | Digit selection |
| dp | Output | Decimal point |
| vgaRed[3:0] | Output | Red color channel |
| vgaGreen[3:0] | Output | Green color channel |
| vgaBlue[3:0] | Output | Blue color channel |
| hsync | Output | Horizontal synchronization |
| vsync | Output | Vertical synchronization |

Physical pin assignments are defined in `slot_machine.xdc`.

### Wager Selection

| SW1 | SW0 | Bet |
|---|---|---:|
| 0 | 0 | 5 |
| 0 | 1 | 10 |
| 1 | 0 | 20 |
| 1 | 1 | 50 |

### Symbol Encoding

| Binary Encoding | Symbol | Color |
|---|---|---|
| 00 | Cherries | Red and green |
| 01 | Bell | Gold |
| 10 | Diamond | Blue |
| 11 | Lucky Seven | Red |

### Hardware Initialization

![Starting Credit Balance](starting_balance.jpeg)

The Nexys A7 seven-segment display shows the initial credit balance
of 100 credits and the selected wager.

## 3. Implementation

### Active Source Files

| File | Description |
|---|---|
| top.v | Top-level system integration |
| stop.v | Game FSM, reel timing, and loss-streak tracking |
| random_gen.v | Pipelined adaptive random outcome generator |
| lfsr.v | 32-bit pseudorandom number generator |
| debounce.v | Push-button synchronization and debouncing |
| scoring.sv | Wager selection, credit management, and payouts |
| seven_seg.sv | Eight-digit seven-segment display controller |
| vga_display.sv | VGA synchronization, graphics, and reel animation |
| slot_machine.xdc | Nexys A7 hardware constraints |

### Clock Architecture

The system operates using a single 100 MHz clock with clock-enable
logic for slower operations.

### Random Generation

A shared 32-bit linear feedback shift register provides pseudorandom
values to the adaptive outcome generator.

Winning or losing reel combinations are determined at the beginning
of each round and stored independently of the reel animation.

### Timing Optimization

The random outcome calculation was divided into multiple registered
pipeline stages to reduce the length of the critical combinational
path while preserving the probability algorithm.

The game controller waits for the outcome_valid signal before
advancing reel timing.

### VGA Graphics

- Resolution: 640 × 480
- Refresh rate: approximately 59.52 Hz
- Pixel-enable rate: 25 MHz
- Symbol size: 64 × 64 pixels
- Animation rate: approximately 10 symbol changes per second

Graphics are generated using pixel-coordinate calculations and
8 × 8 pixel-art patterns rather than a full framebuffer.

### Credit Management

The scoring module deducts the wager at the beginning of each round,
stores the selected wager, and awards credits after the reels stop.

## 4. Running the Project

1. Download or clone this repository.

```bash
git clone https://github.com/N-SENDON/CPE487-Project.git
```

2. Create a new RTL project in Vivado.
3. Select the Nexys A7-100T device (xc7a100tcsg324-1).
4. Add the following eight design source files:

   - top.v
   - stop.v
   - random_gen.v
   - lfsr.v
   - debounce.v
   - scoring.sv
   - seven_seg.sv
   - vga_display.sv

5. Set top as the top-level module.
6. Add slot_machine.xdc as the constraints file.
7. Run synthesis and implementation.
8. Review the timing summary.
9. Generate the bitstream.
10. Program the FPGA using Vivado Hardware Manager.
11. Connect the VGA monitor.
12. Select a wager and press the spin button.

**Important:** Only include the active source files listed above.
Earlier implementations and development testbenches may contain
incompatible interfaces or duplicate module definitions.

## 5. Modifications from the Original Design

Original project:
[FPGA Slot Machine by Ryan Yeo](https://github.com/ryandc-yeo/FPGA-Slot-Machine)

| Feature | Original Design | Our Implementation |
|---|---|---|
| FPGA | Basys 3 | Nexys A7-100T |
| HDL | Verilog | Verilog and SystemVerilog |
| Random generation | Four 5-bit LFSRs | Shared 32-bit LFSR |
| Clock architecture | Multiple divided clocks | Single clock with enables |
| Game controller | Independent counters | Finite state machine |
| Scoring | Combinational feedback | Sequential credit storage |
| Wagers | Fixed | Adjustable |
| Winning probability | Random matches | Adaptive probability |
| Display | Four-digit seven-segment | VGA and eight-digit seven-segment |
| Graphics | Numeric display | Colored reel symbols |
| Timing | Original random logic | Pipelined outcome generator |
| Constraints | Missing | Nexys A7-specific XDC |

The additional wager switches and VGA outputs demonstrate
modifications to the top-level hardware interface and corresponding
FPGA constraints.

## 6. Results and Verification

### Hardware Testing

| Test | Result |
|---|---|
| Bitstream generation | Successful |
| FPGA programming | Successful |
| VGA monitor output | Verified |
| Colored reel symbols | Verified |
| Sequential reel animation | Verified |
| Wager deduction | Verified |
| Winning payouts | Verified |
| Credit balance updates | Verified |
| Adaptive probability algorithm | Implemented |

### Three-Symbol Winning Combination

![Triple Sevens](triple_sevens.jpeg)

Three matching lucky sevens demonstrate a qualifying winning
combination with a payout of twice the original wager.

### Four-Symbol Winning Combination

![Quadruple Cherries](quad_cherries.jpeg)

Four matching cherries demonstrate a winning combination with
a payout of five times the original wager.

### Preliminary Probability Testing

| Metric | Result |
|---|---:|
| Total spins | 100 |
| Winning spins | 33 |
| Losing spins | 67 |
| Observed winning percentage | 33% |
| Theoretical long-term win rate | 30.07% |
| Absolute difference | 2.93 percentage points |

Hardware testing produced an observed win rate of 33% across
100 spins, which is reasonably close to the theoretical
long-term win rate of 30.07%.

These results are consistent with the intended behavior of the
adaptive probability algorithm. Further testing would be needed
to establish long-term statistical accuracy.

### Simulation

Development testbenches were created for random generation, the
game controller, clock divider, and reel timing.

Some development testbenches require updating to reflect the final
module interfaces and random generator pipeline latency.

## 7. Development Process

We began by researching existing FPGA slot machine designs and
selected Ryan Yeo's implementation as our starting point.

The project was divided into hardware integration, random
generation, game control, scoring, and display systems.

After developing the individual modules, the code was combined
through GitHub and integrated in Vivado. The final development
stage involved resolving synthesis and timing issues and testing
gameplay on the Nexys A7-100T FPGA.

### Engineering Challenges

One of the main challenges was adapting the original Basys 3
implementation to the Nexys A7. This required updating hardware
constraints and module interfaces.

During implementation, timing violations were identified in the
random generator and addressed through pipelining.

Additional debugging was required to display reel symbols
correctly, implement sequential reel animation, and ensure that
winning combinations awarded the correct credits.

The integrated system was subsequently tested on physical hardware.

### Challenges and Solutions

| Challenge | Solution |
|---|---|
| Missing hardware constraints | Created Nexys A7-specific XDC assignments |
| Random generator limitations | Implemented a shared 32-bit LFSR |
| Timing violations | Pipelined the random outcome calculation |
| VGA output | Integrated synchronization and RGB signals |
| Numeric reel graphics | Implemented colored pixel-art symbols |
| Immediate reel changes | Connected animation to individual reel-stop signals |
| Incorrect credit updates | Revised scoring and wager-based payouts |

### Team Contributions

| Team Member | Primary Responsibilities |
|---|---|
| Nicolás Sendón | FPGA integration, hardware constraints, button debouncing, and poster development |
| Soham Panigrahi | LFSR, adaptive probability, game FSM, reel timing, and simulation |
| Affan Vanees | Wager selection, credit management, scoring, VGA graphics, and seven-segment display |

GitHub was used to manage individual contributions and combine
the modules into a complete working design.

## 8. Future Improvements

- Synthesized sound effects.
- Celebratory sounds for winning rounds.
- Background chiptune music.
- Smoother reel animation.
- VGA text rendering and outcome notifications.
- Dedicated LED status indicators.
- Virtual cash-out functionality.
- Extended probability testing.
- Credit overflow protection.

## References and Acknowledgments

- [Original FPGA Slot Machine — Ryan Yeo](https://github.com/ryandc-yeo/FPGA-Slot-Machine)
- [Digilent Nexys A7 Reference Manual](https://digilent.com/reference/programmable-logic/nexys-a7/reference-manual)
- [Digilent Nexys A7 Master Constraints](https://github.com/Digilent/digilent-xdc/blob/master/Nexys-A7-100T-Master.xdc)
- CPE 487 Digital Systems Design course materials.

### AI Disclosure

ChatGPT were used to assist with HDL code development,
code revisions, troubleshooting, and project documentation.

Specific ChatGPT assistance included:

- Top-level module integration and FPGA constraints.
- Random generator pipelining and timing optimization.
- VGA symbol rendering and reel animation.
- Scoring and payout logic corrections.
- README drafting, formatting, and technical corrections.

The team adapted and integrated the implementation and performed
hardware testing on the Nexys A7-100T FPGA.
