


utl::report "###############################################################################"
utl::report "# 01-02: Core and Die Area"
utl::report "###############################################################################"
# Dimensions:                          [um]
#   final chip size (4sqmm) 2000.0 x 2000.0
#   seal ring thickness       42.0 ,   42.0 x2
#   bonding pad               70.0 ,   70.0 x2
#   io cell depth            180.0 ,  180.0 x2
#   power ring                10.92,   10.92x2
#   ---------------------------------------
#   -> OR die area          1916.0 x 1916.0
#   -> OR core area         1394.2 x 1394.2
# The sealring is added after OpenROAD
# hence the OR die area is the final chip size minus the sealring thickness on each side

set chipH       1916; # OR die height (top to bottom)
set chipW       1916; # OR die width (left to right)
set padD        180; # pad depth (edge to core)
set padW        80; # pad width (beachfront)
set padBond     70; # bonding pad size
set searling    42;`     


# power ring: VDD and VSS lines side by side, each wide enough for 3 TopVia1 cuts side by side
# (TV1.d: 3 * 0.42 + 2 * 0.42 + 2 * 0.42 = 2.94 um of TopMetal1)
set powerRingWidth     3.0;  # per line
set powerRingSpacing   1.64; # between the two lines, TM1.b
set powerRingClearance 1.64; # to core and to pads, TM1.b (Metal4 needs at most 0.6, Mn.f)
set powerRing [expr {2 * $powerRingClearance + $powerRingSpacing + 2 * $powerRingWidth}]

# starting from the outside and working towards the core area on each side
set coreMargin [expr {$padD + $padBond + $powerRing}];