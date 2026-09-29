


/*
Virtual memory is organized into fixed-sized blocks (conventionally 4 KiB)
 called pages that are analogous to cache lines
*/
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
} virtual_address_t;

typedef struct packed {
    
} physical_address_t;













