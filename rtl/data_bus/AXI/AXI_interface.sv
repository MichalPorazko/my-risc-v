/* Copyright (c) 2024 Tobias Scheipel, David Beikircher, Florian Riedl
 * Embedded Architectures & Systems Group, Graz University of Technology
 * SPDX-License-Identifier: MIT
 * ---------------------------------------------------------------------
 * File: wishbone_interface.sv
 */


interface axi_lite_interface #(
    parameter int ADDR_WIDTH = 32,
    parameter int DATA_WIDTH = 32
);

    logic [ADDR_WIDTH-1:0]   awaddr;
    logic                    awvalid;
    logic                    awready;
    logic awid

    logic [DATA_WIDTH-1:0]   wdata;
    logic [DATA_WIDTH/8-1:0] wstrb;
    logic                    wvalid;
    logic                    wready;

    logic [1:0]              bresp;
    logic                    bvalid;
    logic                    bready;

    logic [ADDR_WIDTH-1:0]   araddr;
    logic                    arvalid;
    logic                    arready;
    logic [3:0]                   arlen;
    logic [2:0] arsize;
    logic [1:0] arburst;
    logic [1:0] arlock;
    logic [3:0] archache;
    logic [2:0] arprot;

    logic [DATA_WIDTH-1:0]   rdata;
    logic [3:0] rid;
    logic [1:0]              rresp;
    logic                    rvalid;
    logic                    rready;
    logic rlast;

    modport manager (...);
    modport subordinate (...);
endinterface

interface wishbone_interface;
    logic [31:0] araddr;
    logic [3:0] arid;
    logic [3:0] arlen;
    
    
    logic [31:0] dat_mosi;
    logic [31:0] dat_miso;
    logic cyc;
    logic stb;
    logic we;
    logic ack;
    logic err;

    modport master (
        output cyc,
        output stb,
        output adr,
        output sel,
        output we,
        output dat_mosi,
        input ack,
        input err,
        input dat_miso
    );

    modport slave (
        input adr,
        input sel,
        input dat_mosi,
        input cyc,
        input stb,
        input we,
        output ack,
        output err,
        output dat_miso
    );

    
endinterface
