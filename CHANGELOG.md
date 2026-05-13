# Changelog  
All notable changes to this project will be documented in this file.  
  
The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),  
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).  

## [Unreleased]

## [3.12.0-beta.18] 2026-03-11

### Changed

- Updated commentaries on utils programs and readme to better understanding while running the programs.


## [3.12.0-beta.17] 2026-03-10

### Fixed

- GUI issues that prevented some values to be correctly shown.


## [3.12.0-beta.16] 2026-03-10

### Changed

- Test3 coe file updated. Commentary on some utils programs.


## [3.12.0-beta.15] 2026-03-10

### Changed

- Comments on certain *.s program files, in order to help us debug/test.


## [3.12.0-beta.14] 2026-03-10

### Changed

- Updated *.s program files with comments on PC and Instructions in hexa alongside each instruction line.


## [3.12.0-beta.13] 2026-03-10

### Changed

- Updated coe files for programs with previous ending infinite loops.


## [3.12.0-beta.12] 2026-03-09

### Added

- Explanation of `utils/RV32I_7_base_instrs_example.{s,coe}` in `utils/README.md`. That file was cut-paste from `README.md`, and updated.


## [3.12.0-beta.12] 2026-03-09

### Added

- Details and expected results for each program in README.

### Changed

- Example programs in utils modified to always reach end of program, halt, instead of infinte loop.

## [3.12.0-beta.11] 2026-03-09

### Added

- Minor clarification comments on certain files.

### Changed

- `docs/instructions_to_implement.xlsx`, second tab, to reflect the addition of the "halt_left" flag on the debugging data frame.
- `utils/*.{coe,s}` files in order to add a final HALT required instruction. Some of these files need review yet.

#### Ruby

- Updated displayed version on ext app.
- Changed default path to COE file to load through the "IM_RW" button.
- Improved GUI response through `MainWindow#force_immediate_gui_refresh()`.
- Improved GUI response when receiving a debugging data frame.
- Now when you load a program to the RV32 through IM_RW, an information box appears showing you success (will show a warning/error message if something has gone sideways).

### Fixed

#### Verilog

- We realized that there's no way to "figure it out" in the ext app, through inspecting the last debugging data frame, if a HALT instruction has left the RV32 pipeline. Due to this, we added that information as part of the debugging data frame. On the Verilog side, files changed: `src/retail/debug.v` and `src/retail/top_layer.v`.
- `src/retail/debug.v` now sets a sync restart value for `o_tx_data` as a safety measure, recommended by Linter (Vivado).

#### Ruby

- GUI box where the register values are shown was slightly expanded to show high/long values correctly.
- Fixed glitch on "IM_RW" button.
- Fixed glitch in the "receiving debug data" alerter. It was wrongly turned on, at certain points.
- `MainWindow#finished_busy()` can be called by non-main threads, and as it deals with the GUI, everything must be embraced by a **chore**.
- `Artix7UART::STEP_CMD_CODE` and `Artix7UART::RUN_CMD_CODE` had their values swapped.
- If a **HALT instruction left** the RV32 pipeline is no longer discovered through magical inspections, but received explicitely in a debugging data frame. Everything regarded was changed to work with this new way.
- On the other hand, if the RV32 system is in a **pristine** state or not, is now discovered through magical inspections (most of the time we inspect the last debugging data frame; the rest of the time is hardcoded when you do an IM_RW; on unknown state, is assumed pristine). This in an improvement that fixes some mismatches found.
- Many fixes have been implemented to deal with UART matters. We found out that `Serial#getbyte()` is non-blocking. Workarounds have been made to deal with this matter; and robustness was built on top of the workarounds to deal with matters as board disconnection at random points (even in the middle of transmitting a debugging data frame), killing the program with the connection still open, etc.
- A case where different threads may conflict (race condition) was detected (in `Artix7UART#disconnect()`), and the proper mutex was applied.


## [3.12.0-beta.10] - 2026-03-05

### Changed

- Updated displayed version on ext app.
- Added comments to `IF_ID_register.v` for clarity.
- Changed how mux 12 works in `top_layer.v` so it makes sense with how the mux 8 works, as they are analogous.


## [3.12.0-beta.9] - 2026-02-06

## Added

- Added modified copy of top_layer for testing purposes.

## Changed

- Modified test for top_layer that runs a program with STEPs, rewrites IM, and runs it.

## Fixed

- Fixed wiring on top_layer, global_FSM, that was intended for testing purposes.


## [3.12.0-beta.8] - 2026-02-05

## Changed 

- Added write enable input in halt module to stop between step commands. Top layer connection updated.


## [3.12.0-beta.7.1] - 2026-02-04

## Fixed

- Typo in Test3, out of range value on addi instruction.


## [3.12.0-beta.7] - 2026-02-04

## Added

- Added tests programs to run with their associated .coe files.

## Fixed

- Fixed bugs associated with flush when stalling, branching with stalling, and stores in ldst_alligner. Fixed top_layer version that was missing.

## Changed

- If else condition on IF/ID register updated to give stall priority over flush, and flush priority over normal operation.
- Control signal MemtoReg on store instructions is high to select the right input from last mux7. Condition updated in ldst_alligner to select store or load.


## [3.12.0-beta.6.1] - 2026-02-02

## Fixed

- Added missing connections on hazard_detection unit from control signals and missing MemWrite output on MEM/WB register.


## [3.12.0-beta.6] - 2026-01-31

## Added

- Added assembler and .coe file of fisrt program example with a few instructions.

## Changed

- Implemented new output on control module for hazard_detection unit to consume on jump related stalls. Modules top_layer, control and hazard_detection updated.
- Testbench for top_layer updated.


## [3.12.0-beta.5.2] - 2026-01-30

## Fixed

- Hotfix: wire sizes on muxes11 and 12 fixed.


## [3.12.0-beta.5.1] - 2026-01-30

## Fixed

- Added missing word size on top_layer mux7 wire.
- Changed connections on top_layer_tb to simulate uart rx command inputs.


## [3.12.0-beta.5] - 2026-01-30

### Added

- Test for hazard_detection. First approach of top_layer testbench.

### Fixed

- Implemented missing connections on top_layer module.


## [3.12.0-beta.4] - 2026-01-23

### Added

- Tests for IM_rewriter_tb, debug, and global_FSM implemented.


## [3.12.0-beta.3] - 2026-01-19

### Added

- Testbench for ldst_aligner.

### Changed

- Tests for ALU_4_op_tb, ALU_control, control, data_RAM updated. 


## [3.12.0-beta.2] - 2026-01-15

### Added

- Testbench for halt module implemented.

### Changed

- Tests for IF_ID_register, ID_EX_register, EX_MEM_register, MEM_WB_register and PC modules updated.


## [3.12.0-beta.1] - 2026-01-04

### Added

- Implemented new instructions: LB, LH, LBU, LHU, SB, SH.

### Changed

- Updated documentation to reflect current state of the development.


## [3.12.0-alpha.7] - 2026-01-02

### Added

- Implemented new instruction: LUI.


## [3.12.0-alpha.6] - 2026-01-02

### Added

- Implemented new instruction: JAL.


## [3.12.0-alpha.5] - 2026-01-01

### Added

- Implemented new instruction: JALR.


## [3.12.0-alpha.4] - 2025-12-31

### Added

- Implemented new instruction: BNE.


## [3.12.0-alpha.3] - 2025-12-31

### Added

- Implemented new instructions: ADDI, SLTI, SLTIU, XORI, ORI, ANDI, SLLI, SRLI, SRAI. They are all arithmetic-logic I-type instructions.


## [3.12.0-alpha.2] - 2025-12-31

### Added

- Implemented new instructions: SLL, SLT, SLTU, XOR, SRL, SRA. They are all R-type instructions.


## [3.12.0-alpha.1] - 2025-12-30

### Changed

- Documentation updated, specially the XLSX. The rest of the instructions to implement were added to the main tab, as a guideline.


## [3.11.0-beta.1] - 2025-12-29

### Added

- External app completely re-worked and extended, form the ashes of the TP_2.

### Fixed

- `control.v` was returning `HIGH` for the `ALUOp` control signal on a `NOP` instruction, which is wrong (all control signals must be `LOW` during a `NOP`).
- `ALU_control.v` had to be changed to commit to the last fix.


## [3.10.0-beta.2] - 2025-12-25

### Changed

- `docs/AdC_TP3_git.png` & friend updated to reflect the horizon.


## [3.10.0-beta.1] - 2025-12-25

### Added

- Instantiation, and wiring/rewiring of the _new_ (some of them are actually reused from TP_2, namely `UART.v`, `baud_rate_generator.v`) modules on `top_layer.v`. This new version of the `top_layer.v` is release candidate for 3.10 and is ready to be tested.

### Fixed

- Bug on `IM_rewriter.v`. Previously, this module handled the torch of the runtime to the `global_fsm` while the `uart_rx` flag `tx_data_rdy` was still high, and this can be interpreted by an incoming command by the `global_fsm`, so now a new state was introduced before `DONE_S` in `IM_rewriter.v`: `WAIT_RX_IDLE_S` that awaits for the `tx_data_rdy` flag to go `LOW` before passing to `DONE_S` and handling the runtime torch to the `global_fsm`.


## [3.10.0-alpha.9] - 2025-12-25

### Added

- `global_FSM.v` coded.
- `IM_rewriter.v` coded.
- `debug.v` coded.

### Changed

- Updated documentation related to versioning: `docs/AdC_TP3_git.drawio`, `docs/AdC_TP3_git.png`, and `docs/VERSION_map.txt`.
- Aesthetic only changes to `docs/instructions_to_implement.xlsx`.
- On `top_layer`, changes were applies regarding how to reset the pc, and the halt modules.

### Fixed

- Bug on `halt.v`. Paired with `global_FSM.v` depending on if you used RUN_CMD or STEP_CMD by STEP_CMD to "finish with the program", the HALT instruction would actually leave the pipeline, or not, by 1 cycle, respectively. With the bugfix, we ensure that in both cases the HALT instruction gets absolutely out of the pipeline, and remains filled with NOP instructions.
- On `EX_MEM_register.v`, naming of certain input and ouput got obsolete. They were updated to match `RV32I_pipeline_v3` graph.


## [3.10.0-alpha.8] - 2025-12-21

### Changed

- Moved all the UART related modules from `src` to `src/retail` as they are now part of 3.10. Its code was also reviewed and slightly modified with aesthetic matters to make sense with the rest of the code.


## [3.10.0-alpha.7] - 2025-12-21

### Added

- To `docs/instructions_to_implement.xlsx` debugging data to send through `uart_tx`. 428 bytes of longitude takes the burst.
- To `docs/instructions_to_implement.xlsx` entries for NOP and HALT new implemented instructions.

### Fixed

- Bug on `id_ex_register`: `ALUOp` control signal was still being treated as having 2 bits long, when now it's monobit.


## [3.10.0-alpha.6] - 2025-12-20

### Added

- On `top_layer.v` support for reset of the `pc`, after a rewrite to the `instr_ram`.


## [3.10.0-alpha.5] - 2025-12-20

### Added

- `halt.v` module introduced. Deals with the HALT instruction.
- On `control.v` added support for the HALT and NOP instructions.
- On `top_layer.v`, listed all the wiring needed to "tap" and survey debugging data. Represented on our main graph too.
- On `top_layer.v`, introduced and re-wired everything around the new `halt` module.

### Changed

- On `IF_ID_register.v` the NOP constant value, from the standard one, to "custom-1" reserverd opcode, for ease.

### Fixed

- The writing on `register_file.v` must be done in the falling clk edge (negedge), otherwise introduces a data hazard case.


## [3.10.0-alpha.4] - 2025-12-18

### Added

- Support for debugging on `register_file.v`.
- The top layer was upgraded in order to support purpose, and changes on `register_file.v`.


## [3.10.0-alpha.3] - 2025-12-18

### Added

- New functionality in `top_layer.v`: support for instructions re-writing on the instr_ram. This meant to add a mux, and a few wires.

### Changed

- Renamed the instruction and data memory IPCore blocks so they follow a pattern.


## [3.10.0-alpha.2] - 2025-12-18

### Changed

- `data_RAM.v` is now a True Dual Port RAM, instead of a Single Port RAM. This is needed to introduce debugging features.
- `top_layer.v` was modified accordingly, to support these changes on `data_RAM.v`.


## [3.10.0-alpha.1] - 2025-12-17

### Added

- `PC.v`, `IF_ID_register.v`, `ID_EX_register.v`, `EX_MEM_register.v`, `data_RAM.v` and `MEM_WB_register.v` received support for a high level write enable. This is needed for commanding high level control and debugging features. - `top_layer.v` was modified accordingly, to support these changes on individual modules.


## [3.7.0-beta.2] - 2025-12-16

### Changed

- Documentation updated to reflect new version branching.


## [3.7.0-beta.1] - 2025-12-16

### Changed

- Passed `top_layer.v` from `src` to `src/retail` as it was fully refactorized for the current TP_3_7 branch release candidate (beta for now) version.
- Small aesthetic change on `control.v`.


## [3.7.0-alpha.8] - 2025-12-14

### Changed

- `ID_EX_register.v` and `EX_MEM_register.v` were simplified, as every signal related to the branching matter aren't needed anymore because of it being moved to the ID stage (instead of happening on EX).
- For the same last reason, the ALU (`ALU_4_op.v`) doesn't need anymore to produce a zero, as it was only used for the branching matter. This and the carry were cleaned from the ALU, simplifying it.
- A simplification happened to on `ALU_control.v` as it doesn't have to handle the branching matter anymore.
- Previous mentioned change chained a change on `control.v`. The ALUOp output signal was simplified, because it doesn't have to encode a branch instruction there anymore, as it's not taken into account anymore by the `ALU_control.v`.


## [3.7.0-alpha.7] - 2025-12-13

### Changed

- Removed magic numbers from RTL code on several files.
- `hazard_detection.v` and `IF_ID_register.v` refactored to fit to "Reducing the Delay of Branches" (4.9 on reference book). These are ready for testbenching.


## [3.7.0-alpha.6] - 2025-12-13

### Changed

- `forwarding.v` was updated in order to fit to "Reducing the Delay of Branches" (4.9 on reference book). This is ready for testbenching.


## [3.7.0-alpha.5] - 2025-12-13

### Added

- Enable functionality (control signals) on `PC.v` and `IF_ID_register.v`, as for them to work with the `hazard_detection.v`.

### Removed

- Syntax sugar on files `ALU_control.v` and `forwarding.v`.

### Fixed

- Typo in comments in `imm_gen.v`


## [3.7.0-alpha.4] - 2025-12-12

### Fixed

- `instr_RAM.v` and `data_RAM.v` now work on the clk falling edge, instead of raising edge.


## [3.7.0-alpha.3] - 2025-12-11

### Added

- `ID_EX_register.v`: rs1 and rs2 instruction fields are now tracked up to the ID/EX register as the forwarding module makes use of them.


## [3.7.0-alpha.2] - 2025-12-11

### Added

- Forwarding unit coded.
- Hazard detection unit coded.

### Changed

- "top_layer.v" was downgraded to the non-retail dir as it's outdated for this version, for now.


## [3.7.0-alpha.1] - 2025-12-10

### Added

- All 4 in-between stages registers for the pipelined system were coded.

### Changed

- Small aesthetyc changes, simplifications, and comments introduced on several source files.
- Documentation updated. It's 32 instructions that we have to implement, not 33.


## [3.3.1-beta.3] - 2025-12-06

### Added

- A pair of files for testing purposes. One is an assembly version of it for reference `utils/RV32I_7_base_instrs_example.s`; the other is the translated version to machine code, a COE to be loaded in the IPCore belonging to the instr_ram `utils/RV32I_7_base_instrs_example.coe`.

### Changed

- `docs/instructions_to_implement.xlsx` updated with more useful info.


## [3.3.1-beta.2] - 2025-12-06

### Fixed

- Quickfix on `top_layer.v` on the data_RAM instantiation.


## [3.3.1-beta.1] - 2025-12-05

### Added

- `top_layer.v` added to `src/retail` and updated for current release candidate 3.3.1. Maps to FIGURE 4.21 on our reference book.


## [3.3.1-alpha.7] - 2025-12-05

### Added

- `control.v` coded.

### Changed

- Modified some comments and constants name on `ALU_control.v`, so they make sense against the `control.v` code.
- `docs/instructions_to_implement.xlsx` updated with more useful info.


## [3.3.1-alpha.6] - 2025-12-05

### Added

- `ALU_control.v` coded.

### Changed

- `imm_gen.v` simplified aesthetically.
- For now the `top_layer.v` was moved out from the `src/retail` dir to just `src` as it's currently outdated.


## [3.3.1-alpha.5] - 2025-12-04

### Added

- `adder.v` coded.
- Comment on some modules, warning to not use other than the default parameter values to instantiate, unless RV32I has to be violated.


## [3.3.1-alpha.4] - 2025-12-04

### Changed

- `imm_gen.v` finished.
- Documentation was improved.


## [3.3.1-alpha.3] - 2025-12-04

### Added

- `imm_gen.v` template (module not finished yet).


## [3.3.1-alpha.2] - 2025-12-04

### Added

- `data_RAM.v` module.
- More comments on `ALU_4_op.v`. Reviewed.
- New IPCore references on `ip/`.
- Minor comments on `docs/instructions_to_implement.xlsx`.

### Changed

- `instr_RAM.v` instantiated module named changed from `BMG_single_port_RAM` to `BMG_single_port_IRAM`.

### Fixed

- Fixed typo on `register_file.v`.


## [3.3.1-alpha.1] - 2025-12-03

### Changed

- Source files belonging to the current flow of development are now under "src/retail" dir.
- Added comments and aesthetic changes to "register_file.v".
- "test/retail/top_layer_tb.v" renamed to "test/retail/top_layer_3_3_tb.v" so to not overwrite new tb versions of the top layer. As a reminder, v3.3.0 maps to FIGURE 4.6 in the reference book.


## [3.3.0-1] - 2025-12-03

### Changed

- Testbenches belonging to the current flow of development are now under "test/retail" dir.
- Small aesthetic changes on last set of testbenches developed, to respect conventions.


## [3.3.0] - 2025-12-01

### Changed

- test/top_layer_tb: Completed and validated full testbench for module.
- Version promoted from beta to stable.


## [3.3.0-beta.2] - 2025-11-27

### Added

- test/PC_tb: testbench for the PC module.
- test/PC_adder_tb: testbench for the PC_adder.
- test/top_layer_tb: testbench for the top module.


## [3.3.0-beta.1] - 2025-11-24

### Added

- docs/VERSION_map.txt: helper to map certain version (could be a commit) to parts of the book.
- docs/AdC_TP3_git.{drawio|png}: helper to understand git branching.
- utils/BMG_single_port_RAM_addr_map.coe: the instruction RAM shall be pre-loaded with this COE for testbenching purposes.

### Changed

- src/top_layer.v: mimics FIGURE 4.6 of the book.


## [3.3.0-alpha.4] - 2025-11-24

### Added

- docs/consigna_2025.pdf as documentation. Some renaming took place for order.
- IPCore module created: BMG_single_port_RAM.

### Changed

- docs/instructions_to_implement.xlsx tidied up. Tabs renamed. Information added to main tab. Filtering applied.
- src/instruction_ROM.v is now src/instr_RAM.v. Not only its name was changed but its content. Now we instantiate a BMG_single_port_RAM instead of a BMG_single_port_ROM.

### Removed

- IPCore BMG_single_port_ROM. No ROM will be used as instruction memory, but a RAM.


## [3.3.0-alpha.3] - 2025-11-09

### Added

- PC module created: Program Counter.
- PC_adder module created: Accessory module to the PC.

### Changed

- On several modules, renamed NB_DATA for NB_WORD to improve understanding.


## [3.3.0-alpha.2] - 2025-11-09

### Added

- docs/COE_files.png as documentation.
- IPCore module created: BMG_single_port_ROM. Notice the README.md associated that indicates where to map these files to the Vivado project.
- instruction_ROM module, which shall hold up to 64 instructions.

### Changed

- Main README.md to reflect more asserted what the project is about.


## [3.3.0-alpha.1] - 2025-11-08

### Added

- Base 3.3 version.
