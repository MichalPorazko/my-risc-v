// Fixed *physical* map for the proposed shared-bus SoC.
// This is independent of the legacy rtl/SoC/memory_map.sv configuration.
package soc_map_pkg;
  import rv32_memory_pkg::*;

  typedef enum logic [3:0] {
    TARGET_BOOT_ROM, TARGET_SRAM, TARGET_CLINT, TARGET_PLIC,
    TARGET_UART, TARGET_SPI, TARGET_GPIO, TARGET_DMA,
    TARGET_I3C, TARGET_BIOSIGNAL, TARGET_MAIN_RAM,
    TARGET_UNMAPPED = 4'hf
  } target_t;

  typedef enum logic [1:0] {
    ACCESS_READ, ACCESS_WRITE, ACCESS_EXECUTE
  } access_t;

  // A deliberately small PMA subset, not a PMP or page-permission checker.
  // allowed_sizes[0/1/2] means an aligned byte/halfword/word is supported.
  typedef struct packed {
    logic readable;
    logic writable;
    logic executable;
    logic cacheable;
    logic idempotent;
    logic [2:0] allowed_sizes;
  } pma_t;

  typedef struct packed {
    target_t target;
    paddr_t start_addr;
    paddr_t end_addr;  // EXCLUSIVE: start_addr <= address < end_addr
    pma_t pma;
  } region_t;

  typedef struct packed {
    logic hit;
    logic access_ok;
    target_t target;
    paddr_t offset;
    pma_t pma;
  } decode_t;

  localparam pma_t ROM_PMA = '{1'b1, 1'b0, 1'b1, 1'b0, 1'b1, 3'b111};
  localparam pma_t RAM_PMA = '{1'b1, 1'b1, 1'b1, 1'b1, 1'b1, 3'b111};
  localparam pma_t IO_PMA  = '{1'b1, 1'b1, 1'b0, 1'b0, 1'b0, 3'b100};
  // Proposed 16550-compatible UART: byte register accesses.
  localparam pma_t UART_PMA = '{1'b1, 1'b1, 1'b0, 1'b0, 1'b0, 3'b001};

  // These are address reservations, NOT instantiated memories/peripherals.
  // In particular the 64 MiB PLIC aperture does not allocate 64 MiB of RAM.
  localparam int unsigned REGION_COUNT = 11;
  localparam region_t REGIONS [REGION_COUNT] = '{
    '{TARGET_BOOT_ROM,  paddr_t'('h0000_1000), paddr_t'('h0000_5000), ROM_PMA},
    '{TARGET_SRAM,      paddr_t'('h0001_0000), paddr_t'('h0002_0000), RAM_PMA},
    '{TARGET_CLINT,     paddr_t'('h0200_0000), paddr_t'('h0201_0000), IO_PMA},
    '{TARGET_PLIC,      paddr_t'('h0c00_0000), paddr_t'('h1000_0000), IO_PMA},
    '{TARGET_UART,      paddr_t'('h1000_0000), paddr_t'('h1000_1000), UART_PMA},
    '{TARGET_SPI,       paddr_t'('h1004_0000), paddr_t'('h1004_1000), IO_PMA},
    '{TARGET_GPIO,      paddr_t'('h1006_0000), paddr_t'('h1006_1000), IO_PMA},
    '{TARGET_DMA,       paddr_t'('h1007_0000), paddr_t'('h1007_1000), IO_PMA},
    '{TARGET_I3C,       paddr_t'('h1008_0000), paddr_t'('h1009_0000), IO_PMA},
    '{TARGET_BIOSIGNAL, paddr_t'('h1009_0000), paddr_t'('h1009_1000), IO_PMA},
    '{TARGET_MAIN_RAM,  paddr_t'('h8000_0000), paddr_t'('h8200_0000), RAM_PMA}
  };
endpackage
