# Round-robin backend

`arbiter.v`, `priority_encoder.v`, and `COPYING` are unmodified copies from
[alexforencich/verilog-axi](https://github.com/alexforencich/verilog-axi), commit
`516bd5dadc3365b7f9e225d2af8fe0b8d804fe53`.

Original paths: `rtl/arbiter.v`, `rtl/priority_encoder.v`, and `COPYING`.
The files retain their MIT copyright and permission notices.

`axil_target_arbiter.sv` selects round-robin, blocking-until-acknowledged mode.
Keeping this implementation as a dependency lets the learning work focus on
request formation, arbitration scope, and release events. These two files
implement selection only; the crossbar data path is not imported.
