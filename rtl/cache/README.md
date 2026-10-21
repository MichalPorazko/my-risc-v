# Cache addressing and storage increment

These are the actual `rtl/cache` modules, not a separate example implementation.
They form a **storage/datapath shell**, not a complete CPU-facing cache. No hit/miss
FSM, pLRU tree algorithm, refill/writeback engine, MMU/TLB/PTW, AXI adapter, or
pipeline hazard integration is implemented by this change.

## Geometry and organization

The baseline `cache_pkg.sv` mixed 32-byte and 64-byte line constants and contained
uncompilable draft declarations. This increment consistently uses four ways,
64 sets, 32-byte lines, 32-bit CPU words and 34-bit physical addresses:

- 8 KiB data capacity; 2 KiB per way.
- PA[33:11] = tag (23 bits), PA[10:5] = set (6 bits), PA[4:0] = line offset.
- Line offset = word offset [4:2] plus byte offset [1:0].
- `NextSet` is `cache_early_addr_t`: {set_index,line_offset}, 11 low address bits.
- 11 <= Sv32's 12 untranslated page-offset bits, so early VA indexing is valid.

`icache_set_t` and `dcache_set_t` are logical set-major reference types: four line
slots and one replacement state per set. The RTL instantiates four `cache_way`
modules: each holds one slot in every set. This is the same two-dimensional
organization viewed by rows versus columns, not two different cache mappings.

The shared `cache` shell owns tags, data, valid and pLRU storage. `dcache` adds
its own dirty arrays. `icache` has no dirty storage and permits only full-line
writes through its storage interface. There is no READ_ONLY_CACHE mode switch
inside the common storage modules. The empty `cache_LRU.sv` policy placeholder
is deliberately untouched; `cache_plru_array.sv` implements only state storage.

## Timing contract

`CacheSetTag`, `CacheSetData` and `CacheSetLRU` are **combinational array addresses**.
Their selected sources are NextSet, the current physical address PAdr, or a
maintenance index. Each array has an independent selection.

The clock boundary is in `cache_way`: on a read edge it captures the selected
row's contents. Address outputs may change immediately; read outputs do not.
Tag and data outputs are held when their read command is disabled. Each array
is modeled as single-port: simultaneous read/write on the same bank is forbidden
and checked by assertions. Writes hold the output, rather than assuming a
macro-specific read-during-write result.

`read_o.tag_read_valid` and `data_read_valid` mark the cycle after a commanded
read. They are NOT CPU response-valid signals, hit indications, or handshake
channels. The saved `tag_set` and `data_set` label each result's originating row.
No additional address register is placed in front of the synchronous read.

The upstream CPU/request pipeline must supply the matching D-stage physical tag
and preserve its request metadata. This shell does not translate NextSet or
register a full request. Selecting PAdr rather than NextSet is not translation.
For a future hit check, pair `read_o.tags[w]` and `read_o.valid[w]` with the
physical tag of THAT lookup, not a newer A-stage request.

The caller must also enforce ordering, translation/permission checks, cancellation,
matching tag/data reads and safe installs. Mark a line valid only once its tag and
all required data are installed. Do not mistake this shell for those controls.

## Status and replacement state

Each way has a 64-bit valid vector: one bit per set. `dcache` holds 4 x 64 dirty
bits. Metadata reads follow the tag row, even when data writes use another row.
Metadata writes have explicit, separate set addresses. Same-edge same-row status
read/write forwards the newly written value. Without a read, the captured result
holds; it is a snapshot, not an always-live view of all subsequent writes.

The pLRU store has 64 entries of three bits each (192 bits per cache). Its read
address is 6 bits. Read and write can address different sets; a same-set write
is forwarded into that edge's read result. The caller supplies `write_state`;
there is no victim computation or replacement update algorithm here.

Reset and `invalidate_all` clear valid, dirty and replacement state; they do NOT
clear tag/data RAMs. They take priority over writes. A D-cache invalidate is
DESTRUCTIVE: a future controller must first preserve/write back dirty data as
required. Neither reset nor invalidate implements cancellation of an outstanding
external transaction.

## SRAM implementation boundary

The behavioral data array exposes one complete 256-bit line per set and way,
matching the Wally-style set-index addressing discussed here. This is NOT a claim
that a 64x256 physical SRAM macro exists in IHP/SKY130/GF180. A technology wrapper
can bank the width; a narrow word-addressed organization needs a different port
schedule and `{set_index,word_offset}` row address. The existing unrelated
`SRAM_pkg.sv` draft and its mixed physical-mapping notes are unchanged and are not
included in this increment's file list. No technology-specific mapping is claimed.

## MMU types

`rtl/defines/mmu_pkg.sv` provides raw VA/PA types, Sv32 VPN/PPN/page-offset views,
PTE encoding and satp encoding. Its 9-bit ASID field describes the encoding, not
an implemented ASID capacity. PTE valid/dirty bits are distinct from cache-line
valid/dirty bits. The package implements neither translation nor permission
checking, and does not invent cached/uncached PTE fields.

Compile `mmu_pkg.sv` before `cache_pkg.sv`. Old malformed FSM draft declarations
were removed from the latter; this change does not select or implement an FSM.
Legacy `cache_constants.shv` and other unrelated drafts are not edited.

## Directed checks

From the repository root, with Verilator and a C++ toolchain installed:

```sh
mkdir -p build/cache_storage
verilator --binary --timing --assert -Wno-fatal \
  --top-module cache_storage_tb \
  --Mdir build/cache_storage/obj_dir \
  -f test/sv/cache/cache_storage.f
./build/cache_storage/obj_dir/Vcache_storage_tb
```

The directed test covers bit-field layouts, same-set/different-tag addresses,
four independent ways, the synchronous read boundary, back-to-back reads,
simultaneous old-data write/new-tag read, byte masks, dirty-bit alignment,
status forwarding, pLRU storage forwarding/hold, and invalidate priority.

**Validation at authoring:** Python checked address decomposition/reconstruction
for 272,144 addresses and the example PTE bit packing. Sources were reviewed.
No SystemVerilog compiler/simulator is installed in the authoring runtime, and
network DNS prevented installation. Consequently the supplied RTL/testbench has
NOT been compiled or simulated here; no passing HDL simulation, synthesis or
full-SoC integration is claimed.

## Primary references

- Wally array addressing: https://github.com/openhwfoundation/cvw/blob/main/src/cache/cache.sv
- Wally status and RAM instances: https://github.com/openhwfoundation/cvw/blob/main/src/cache/cacheway.sv
- Wally internal RAM address register: https://github.com/openhwfoundation/cvw/blob/main/src/generic/mem/ram1p1rwe.sv
- Wally pLRU state storage: https://github.com/openhwfoundation/cvw/blob/main/src/cache/cacheLRU.sv
- Sv32 specification: https://docs.riscv.org/reference/isa/v20260120/priv/supervisor.html
