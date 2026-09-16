# LSU/cache foundation

## Chosen starting geometry

- RV32 (`XLEN = 32`)
- 34-bit reusable physical-address type for future Sv32
- 2-way set associative
- 32-byte cache line (256 bits)
- 2048 data bytes per way
- 64 sets
- 4096 total cache data bytes
- initial SRAM row width: 32 bits
- eight SRAM rows per cache line

For a physical address `PAdr[33:0]`:

```text
PAdr[33:11]  tag          (23 bits)
PAdr[10:5]   set index    (6 bits)
PAdr[4:0]    line offset  (5 bits)
```

For the initial 32-bit SRAM row organization:

```text
PAdr[4:2]    32-bit word number inside the line (0..7)
PAdr[1:0]    byte lane inside the 32-bit word (0..3)
```

## Recommended boundary

The ISA-aware LSU receives an effective address, operation size,
signedness and store source data.  It converts the instruction into one or
two aligned 32-bit memory beats.

The cache receives only aligned physical beats:

- aligned physical address
- read/write
- 32-bit write data
- four byte strobes
- valid/ready
- 32-bit read response and error

Therefore the cache does not need `funct3` and does not perform sign
extension.  The same beat interface can connect the LSU to a cache, an
uncached Wishbone adapter, or the Tiny Tapeout two-word demo memory.

## Suggested array form

Do not pack the whole cache into one giant struct.  Use typed elements and
unpacked memory arrays:

```systemverilog
cache_meta_t      meta_array [CACHE_NUM_WAYS][CACHE_NUM_SETS];
cache_sram_word_t data_array [CACHE_NUM_WAYS]
                                  [CACHE_NUM_SETS]
                                  [CACHE_SRAM_ROWS_PER_LINE];
logic             lru_array  [CACHE_NUM_SETS];
```

The final SRAM-macro wrapper may rearrange these dimensions to match the
macro ports.
