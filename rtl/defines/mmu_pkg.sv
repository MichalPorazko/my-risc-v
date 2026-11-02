


/*
Virtual memory is organized into fixed-sized blocks (conventionally 4 KiB)
 called pages that are analogous to cache lines
*/


localparam int unsigned VIRTUAL_ADDRESS_WIDTH  = 32;
    localparam int unsigned PHYSICAL_ADDRESS_WIDTH = 34;
    localparam int unsigned PAGE_OFFSET_BITS       = 12;
    localparam int unsigned PAGE_BYTES             = 1 << PAGE_OFFSET_BITS;

    localparam int unsigned PAGE_OFFSET_BITS       = 12; //virtual page in bytes

    localparam int unsigned VPN_PART_BITS          = 10;
    localparam int unsigned VPN_BITS               = 20;
    localparam int unsigned PPN0_BITS              = 10;
    localparam int unsigned PPN1_BITS              = 12;
    localparam int unsigned PPN_BITS               = PPN1_BITS + PPN0_BITS;
    localparam int unsigned PAGE_TABLE_LEVELS      = 2;
    localparam int unsigned PAGE_TABLE_ENTRIES     = 1 << VPN_PART_BITS;
    localparam int unsigned PTE_BITS               = 32;
    localparam int unsigned PTE_BYTES              = PTE_BITS / 8;
    localparam int unsigned SUPERPAGE_OFFSET_BITS  = 22;
    localparam int unsigned SUPERPAGE_BYTES        = 1 << SUPERPAGE_OFFSET_BITS;
    // Encoding width, NOT a promise that all 9 ASID bits are implemented.
    localparam int unsigned SATP_ASID_BITS         = 9;



typedef struct packed{

    logic dirty;

    // Each virtual page one page table entry
    PTE_t pte;


    /*
        other status informations
        address bits that specify the physical page number,
         if cached, 
         or information for the OS to find the location on disk,
         if uncached.
    */

} Page_t;


typedef struct packed {

    /*
        The PTEs typically contain additional state to keep track of whether the page is dirty or has been accessed recently
    */
    
} PTE_t;


parameter VIRTUAL_ADDRESS_WIDTH;
parameter PHYSICAL_ADDRESS_WIDTH;

typedef struct packed {
    logic Unallocated, Cached, Uncached;    
} page_state_t;


logic typedef PPN_t;
logic typedef [n-p] VPN_t;



typedef struct packed {
    VPN_t vpn;
    set_offset_t set_offset;
} virtual_address_t;

typedef struct packed {
    
} physical_address_t;




typedef logic [VIRTUAL_ADDRESS_WIDTH-1:0]  vaddr_t;
    typedef logic [PHYSICAL_ADDRESS_WIDTH-1:0] paddr_t;
    typedef logic [PAGE_OFFSET_BITS-1:0]       page_offset_t;
    typedef logic [VPN_PART_BITS-1:0]          vpn_part_t;
    typedef logic [VPN_BITS-1:0]               vpn_t;
    typedef logic [PPN0_BITS-1:0]              ppn0_t;
    typedef logic [PPN1_BITS-1:0]              ppn1_t;
    typedef logic [PPN_BITS-1:0]               ppn_t;
    typedef logic [SATP_ASID_BITS-1:0]         asid_t;

    // First member is most significant in a packed struct.
    // These are alternate *views* of addresses, not additional address spaces.
    typedef struct packed {
        vpn_part_t    vpn1;         // VA[31:22]
        vpn_part_t    vpn0;         // VA[21:12]
        page_offset_t page_offset;  // VA[11:0]
    } sv32_vaddr_fields_t;

    typedef struct packed {
        ppn1_t        ppn1;         // PA[33:22]
        ppn0_t        ppn0;         // PA[21:12]
        page_offset_t page_offset;  // PA[11:0]
    } sv32_paddr_fields_t;

    typedef enum logic { SATP_BARE = 1'b0, SATP_SV32 = 1'b1 } satp_mode_t;
    typedef struct packed {
        satp_mode_t mode;           // bit 31
        asid_t      asid;           // bits 30:22
        ppn_t       root_ppn;       // bits 21:0; physical page-table base
    } sv32_satp_t;

    typedef struct packed {
        ppn1_t      ppn1;           // bits 31:20
        ppn0_t      ppn0;           // bits 19:10
        logic [1:0] rsw;            // bits 9:8, reserved for supervisor software
        logic       dirty;          // D, bit 7: page-level state, NOT cache dirty
        logic       accessed;       // A, bit 6
        logic       global_mapping; // G, bit 5
        logic       user_page;      // U, bit 4
        logic       executable;     // X, bit 3
        logic       writable;       // W, bit 2
        logic       readable;       // R, bit 1
        logic       valid;          // V, bit 0: PTE validity, NOT cache-line valid
    } sv32_pte_t;

    // For a 4 KiB leaf, PA = {PTE.PPN, VA.page_offset}.
    // For a 4 MiB leaf, PA = {PTE.ppn1, VA.vpn0, VA.page_offset};
    // PTE.ppn0 must be zero. Check permissions, validity and faults before use.
    // Bare translation zero-extends a 32-bit address; it does not truncate PA.
    // No cacheability bit is invented here: base Sv32 PTEs do not encode one.









