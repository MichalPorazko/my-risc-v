/* Copyright (c) 2024 Tobias Scheipel, David Beikircher, Florian Riedl
 * Embedded Architectures & Systems Group, Graz University of Technology
 * SPDX-License-Identifier: MIT
 * ---------------------------------------------------------------------
 * File: constants.sv
 */



/*verilator lint_off UNUSED*/

package constants;



  logic [7:0]  ByteM;
logic [15:0] HalfwordM;
logic [31:0] WordM;
logic [63:0] DblWordM;


    // --------------------------------------------------------------------------------------------
    // |                                   Wishbone Constants                                     |
    // --------------------------------------------------------------------------------------------
    localparam bit [31:0] MEMORY_START = 32'h0001_0000;
    localparam bit [31:0] MEMORY_SIZE  = 32'h0000_2000;

    localparam bit [31:0] LEDS_START = 32'h0008_0000;
    localparam bit [31:0] LEDS_SIZE  = 32'h0000_0001;

    localparam bit [31:0] BUTTONS_START = 32'h0008_1000;
    localparam bit [31:0] BUTTONS_SIZE  = 32'h0000_0001;

    localparam bit [31:0] SWITCHES_START = 32'h0008_2000;
    localparam bit [31:0] SWITCHES_SIZE  = 32'h0000_0001;

    localparam bit [31:0] SEGMENTS_START = 32'h0008_3000;
    localparam bit [31:0] SEGMENTS_SIZE  = 32'h0000_0001;

    localparam bit [31:0] UART_START = 32'h0008_4000;
    localparam bit [31:0] UART_SIZE  = 32'h0000_0001;

    localparam bit [31:0] TIMER_START = 32'h0008_5000;
    localparam bit [31:0] TIMER_SIZE  = 32'h0000_0005;

    localparam bit [31:0] VGA_START = 32'h0009_0000;
    localparam bit [31:0] VGA_SIZE  = 32'h0000_9600; // 640 * 480 pixel with 4 bit color depth

    localparam bit [31:0] TEST_START = 32'h0012_0000;
    localparam bit [31:0] TEST_SIZE  = 32'h0000_0005;

    // --------------------------------------------------------------------------------------------
    // |                                    Address Constants                                     |
    // --------------------------------------------------------------------------------------------
    localparam bit [31:0] RESET_ADDRESS = MEMORY_START << 2;

    // --------------------------------------------------------------------------------------------
    // |                                  Instruction Constants                                   |
    // --------------------------------------------------------------------------------------------
    localparam bit [31:0] NOP = 32'h00000013;


    localparam mcause_t MCAUSE_ILLEGAL_INST = 'd2;
    localparam mcause_t MCAUSE_BREAKPOINT = 'd3;
    localparam mcause_t MCAUSE_MACHINE_ECALL = 'd11;
    localparam mcause_t MCAUSE_MACHINE_TIMER_INT = {1'b1, 31'd7};
    localparam mcause_t MCAUSE_MACHINE_EXT_INT = {1'b1, 31'd11};

    localparam ADDRESS_PORT_WIDTH = 5;

    parameter ARCH_WIDTH = 32;

    // ============================================================================
// Memory map
// ============================================================================
`define SDRAM_MEM_ADDR_START 32'h80_000_000
`define SDRAM_SIZE (1024*1024*32)
`define SDRAM_MEM_ADDR_END ((`SDRAM_MEM_ADDR_START) + (`SDRAM_SIZE))

`define SPI_NOR_MEM_ADDR_START 32'h20_000_000
`define SPI_MEMORY_OFFSET      (1024*1024*0)
`define SPI_NOR_MEM_ADDR_END   ((`SPI_NOR_MEM_ADDR_START) + (16*1024*1024))

`define KVSMEM_MEM_ADDR_START `SDRAM_MEM_ADDR_START
`define KVSMEM_MEM_ADDR_END `SDRAM_MEM_ADDR_END

`define RESET_ADDR               (`SPI_NOR_MEM_ADDR_START + `SPI_MEMORY_OFFSET)

endpackage

/*verilator lint_on UNUSED*/
