# FPGA Slot Machine

**CPE 487 — Digital Systems Design | Stevens Institute of Technology | Fall 2026**

![SystemVerilog](https://img.shields.io/badge/Language-SystemVerilog-blue)
![FPGA](https://img.shields.io/badge/Board-Nexys_A7--100T-orange)
![Vivado](https://img.shields.io/badge/Software-Vivado-green)

## 1. Project Overview and Expected Behavior

This project implements an interactive four-reel slot machine in SystemVerilog on the Digilent Nexys A7-100T FPGA. It features VGA graphics, adjustable wagers, pseudorandom outcome generation, adaptive winning probabilities, and virtual credit management.

The project was inspired by an existing Verilog slot machine designed for the Basys 3. We redesigned its architecture to improve functionality, address logic issues, and utilize the additional hardware capabilities of the Nexys A7.

### Gameplay

- The player starts with 100 virtual credits.
- A wager is selected using the onboard switches.
- Pressing the spin button deducts the wager and begins animating the four reels.
- The reels stop sequentially, revealing cherries, bells, diamonds, or lucky sevens.
- Matching symbols award credits according to the payout table.
- The seven-segment display shows the selected wager and remaining credits.
- Spins are disabled when the player has insufficient credits.

### Payout Table

| Combination | Payout |
|---|---:|
| No qualifying match | 0× bet |
| Three matching symbols | 2× bet |
| Four matching symbols | 5× bet |
| Four lucky sevens | 20× bet |

### Adaptive Winning Probability

The game targets an approximately 30% long-term win rate. Instead of relying entirely on randomly matching reels, the outcome is determined at the beginning of each round and revealed through the reel animation.

| Consecutive Losses | Win Probability |
|---:|---:|
| 0 | 23% |
| 1 | 27% |
| 2 | 31% |
| 3 | 35% |
| 4 | 39% |
| 5 | 43% |
| 6+ | 44% |

The probability increases by four percentage points after each loss, capped at 44%, and resets to 23% after a win. This produces a theoretical long-term win rate of approximately 30.07%, assuming independent uniform random samples.

### System Block Diagram

```mermaid
flowchart TD
    A[Buttons and Switches] --> B[Input Controller]
    B --> C[Game FSM]
    D[32-bit LFSR] --> C
    E[Timing Controller] --> C
    C --> F[Reel Registers]
    F --> G[Scoring System]
    G -->|Available Credits| C
    F --> H[VGA Display]
    G --> H
    G --> I[Seven-Segment Display]
    C --> J[LED Indicators]
    G --> J
```

### Finite State Machine

```mermaid
stateDiagram-v2
    [*] --> IDLE
    IDLE --> SPINNING: Valid spin request
    SPINNING --> EVALUATE: All reels stopped
    EVALUATE --> RESULT: Apply payout
    RESULT --> SPINNING: Next spin
    RESULT --> IDLE: Reset
    SPINNING --> IDLE: Reset
    EVALUATE --> IDLE: Reset
```

| State | Function |
|---|---|
| IDLE | Wait for a valid spin request |
| SPINNING | Animate and sequentially stop reels |
| EVALUATE | Calculate payout and update probability |
| RESULT | Display outcome and await next spin |

## 2. Inputs and Outputs

### Hardware Requirements

- Digilent Nexys A7-100T
- VGA-compatible monitor and cable
- USB programming cable
- AMD Vivado Design Suite

### FPGA Interface

| Signal | Direction | Purpose |
|---|---|---|
| `CLK100MHZ` | Input | 100 MHz system clock |
| `BTND` | Input | Spin |
| `BTNR` | Input | Reset |
| `SW[1:0]` | Input | Wager selection |
| `SEG[6:0]` | Output | Seven-segment decoding |
| `AN[7:0]` | Output | Digit selection |
| `DP` | Output | Decimal point |
| `LED[15:0]` | Output | Game status indicators |
| `VGA_R[3:0]` | Output | Red color channel |
| `VGA_G[3:0]` | Output | Green color channel |
| `VGA_B[3:0]` | Output | Blue color channel |
| `VGA_HS` | Output | Horizontal synchronization |
| `VGA_VS` | Output | Vertical synchronization |

Physical pin assignments are defined in [`nexys-a7/slot_machine.xdc`](nexys-a7/slot_machine.xdc).

### Wager Selection

| SW1 | SW0 | Bet |
|---|---|---:|
| 0 | 0 | 5 |
| 0 | 1 | 10 |
| 1 | 0 | 20 |
| 1 | 1 | 50 |

### LED Indicators

| LEDs | Function |
|---|---|
| LED0–LED3 | Individual reel stopping indicators |
| LED4 | Spinning |
| LED5 | Win |
| LED6 | Jackpot |
| LED7 | Insufficient credits |
| LED8–LED15 | Winning and jackpot patterns |

## 3. Implementation

### Source Files

| File | Description |
|---|---|
| `slot_top.sv` | Top-level module connecting all subsystems |
| `slot_fsm.sv` | Game controller, probability algorithm, and reel animation |
| `scoring.sv` | Wager selection, credit management, and payouts |
| `lfsr.sv` | 32-bit pseudorandom number generator |
| `timing.sv` | Clock-enable generation |
| `debounce.sv` | Button synchronization and debouncing |
| `seven_seg.sv` | Eight-digit display controller |
| `vga_display.sv` | VGA synchronization and graphical rendering |
| `slot_machine.xdc` | Nexys A7 hardware constraints |
| `sim/slot_tb.sv` | Behavioral simulation testbench |

The system operates using a single 100 MHz clock. Clock-enable pulses control slower operations, including reel animation. The VGA interface generates a 640 × 480 image at approximately 60 Hz using pixel-coordinate calculations rather than a full framebuffer.

### Running the Project

1. Clone the repository.

```bash
git clone https://github.com/spanig23-cpu/fpga_slot_machine_dsd.git
```

2. Create a new RTL project in Vivado.
3. Select the Nexys A7-100T (`xc7a100tcsg324-1`).
4. Add the eight SystemVerilog files from `nexys-a7/` as Design Sources.
5. Set `slot_top` as the top-level module.
6. Add `nexys-a7/slot_machine.xdc` as the constraints file.
7. Add `sim/slot_tb.sv` as a Simulation Source.
8. Run simulation, synthesis, implementation, and bitstream generation.
9. Program the FPGA through Hardware Manager.
10. Connect the VGA monitor and operate the game.

Only use the current `nexys-a7/` implementation to avoid duplicate module definitions from earlier versions.

## 4. Images and Demonstration

*Project photographs and demonstration video will be included following final hardware validation.*

## 5. Modifications from the Original Design

| Feature | Original Design | Our Implementation |
|---|---|---|
| FPGA | Basys 3 | Nexys A7-100T |
| HDL | Verilog | SystemVerilog |
| Random generation | Four 5-bit LFSRs | Shared 32-bit LFSR |
| Clock architecture | Multiple divided clocks | Single clock with enables |
| Game controller | Independent counters | Finite state machine |
| Scoring | Combinational feedback | Sequential credit storage |
| Reel storage | Display-dependent | Dedicated registers |
| Wagers | Fixed | Adjustable |
| Win probability | Random matches | Adaptive 30% target |
| Display | Four-digit seven-segment | VGA and eight-digit display |
| Constraints | Missing | Nexys A7-specific XDC |

The redesigned architecture separates game logic from display logic, eliminates unintended combinational storage, and reduces redundant timing circuitry. SystemVerilog constructs such as `always_ff`, `always_comb`, enumerated states, and parameterized modules improve readability and maintainability.

## 6. Development Process

The project began with an analysis of the original Verilog implementation. Several issues were identified, including missing hardware constraints, correlated random generators, inefficient reel-stopping logic, and improper credit storage.

The design was subsequently rewritten in SystemVerilog, adapted to the Nexys A7, and expanded with VGA graphics, adjustable wagers, and improved probability logic.

### Engineering Challenges

- **Bitstream generation:** Addressed NSTD-1 and UCIO-1 violations by adding board-specific pin and electrical constraints.
- **Random generation:** Replaced identical five-bit LFSRs with a shared 32-bit generator.
- **Game timing:** Consolidated reel timing into a single FSM.
- **Low win frequency:** Introduced adaptive probability thresholds after observing only one win across eleven preliminary spins.
- **Graphics:** Implemented VGA rendering directly through combinational logic.

### Verification

The included testbench checks reset behavior, wager deduction, reel stopping, and round completion. Extended probability testing, synthesis verification, and final hardware validation are required to confirm the complete design.

### Team Contributions

| Team Member | Responsibilities |
|---|---|
| [Name] | [Contributions] |
| [Name] | [Contributions] |

## 7. Future Improvements

- Synthesized and recorded sound effects.
- Celebratory YIPEEEE sound for wins.
- Descending WOMP WOMP WOMP sound for losses.
- Background chiptune music.
- Improved graphical animations.
- VGA text rendering.
- Virtual cash-out functionality.

## References and Acknowledgments

- [Original FPGA Slot Machine — Ryan Yeo](https://github.com/ryandc-yeo/FPGA-Slot-Machine)
- [Digilent Nexys A7 Reference Manual](https://digilent.com/reference/programmable-logic/nexys-a7/reference-manual)
- [Nexys A7 Master Constraints](https://github.com/Digilent/digilent-xdc/blob/master/Nexys-A7-100T-Master.xdc)
- CPE 487 Digital Systems Design course materials.

**AI Disclosure:** ChatGPT and Claude were used to assist with reference code analysis, SystemVerilog implementation, debugging, FPGA constraints, probability design, GitHub integration, and documentation. The project team is responsible for reviewing and validating the implementation.
