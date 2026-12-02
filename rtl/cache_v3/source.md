

Comparing part of the tag first: useful, but distinguish power from area
The terms you are probably remembering are partial tag comparison, tag filtering, or way halting.

There is published work on partial tag comparison, and the way-halting cache uses a small subset of tag bits to reject ways before activating the rest of the access. The published design uses low-order tag bits, rather than necessarily the MSBs. ietresearch.onlinelibrary.wiley.com

Your reasoning about mismatch is correct:
Some compared bits differ → the full tags cannot match.
Some compared bits match  → the remaining bits still need checking.

However, consider this RTL:
if (request_tag[22:19] == stored_tag[22:19])
    match = request_tag[18:0] == stored_tag[18:0];
else
    match = 1'b0;

Writing the comparisons in that order does not imply that synthesis removes the lower comparator whenever the upper bits differ. The hardware must still exist for accesses where the upper bits match.

There are two distinct goals:
Goal	Possible approach
Reduce switching energy	Early filtering that actually suppresses later RAM or comparator activity
Reduce comparator area	Reuse a smaller comparator over multiple cycles, accepting additional sequencing and latency


An ordinary combinational if is not a guarantee of either optimization. An effective low-power implementation must deliberately control the activity of the later circuitry.

The selected bits also matter. In your earlier example, tags 2, 3, 4, and 5 have identical upper bits. Comparing those MSBs first would reject none of them. Lower tag bits distinguish these particular blocks much better.

I have not implemented partial-tag filtering in this change. The first implementation should establish correct request/result alignment; filtering can then be evaluated against a correct full-tag baseline.