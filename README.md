# FPGA-Based System with UART Interface and Verification Framework

## Overview

This project implements a digital system in Verilog deployed on FPGA, 
featuring multiple hardware modules written in verilog, a UART communication interface, 
a Ruby-based host interface, and a complete verification environment 
with dedicated testbenches.

The system supports execution of example assembly programs.

## Architecture

The sytstem immplements a reduced set of RISC-V instructions (RV32I Base Integer Instruction Set)

- Hardware modules written in Verilog
- UART communication module
- Ruby host-side interface
- Assembly example programs
- Dedicated verification testbenches

## Contributions

Hardware module design, development and implementation: Damian Gonzalez

Verification environment, testbench development, debugging, 
and system validation: Axel Covacich

## Verification

A dedicated verification framework was implemented, including:

- Modular testbenches for each hardware component
- Edge case validation
- Integration testing across modules
- Debugging and behavior correction

## Technologies

- Verilog
- Ruby
- Assembly
- UART communication
- FPGA platform
- Vivado

## Running the Project

1. Synthesize and deploy to FPGA
2. Run Ruby interface
3. Load assembly program
4. Observe UART communication
