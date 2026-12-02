// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design internal header
// See Vtb_cla.h for the primary calling header

#ifndef VERILATED_VTB_CLA___024ROOT_H_
#define VERILATED_VTB_CLA___024ROOT_H_  // guard

#include "verilated.h"
#include "verilated_timing.h"


class Vtb_cla__Syms;

class alignas(VL_CACHE_LINE_BYTES) Vtb_cla___024root final {
  public:

    // DESIGN SPECIFIC STATE
    CData/*7:0*/ tb_cla__DOT__a;
    CData/*7:0*/ tb_cla__DOT__b;
    CData/*0:0*/ tb_cla__DOT__cin;
    CData/*7:0*/ tb_cla__DOT__dut__DOT__sum;
    CData/*7:0*/ tb_cla__DOT__dut__DOT__tree__DOT__g;
    CData/*7:0*/ tb_cla__DOT__dut__DOT__tree__DOT__p;
    CData/*0:0*/ tb_cla__DOT__dut__DOT__tree__DOT__gen_tree__DOT__gen_group__BRA__0__KET____DOT__u_group__DOT__G;
    CData/*0:0*/ tb_cla__DOT__dut__DOT__tree__DOT__gen_tree__DOT__gen_group__BRA__1__KET____DOT__u_group__DOT__cin;
    CData/*0:0*/ tb_cla__DOT__dut__DOT__tree__DOT__gen_tree__DOT__gen_group__BRA__1__KET____DOT__u_group__DOT__G;
    CData/*0:0*/ __VdfgRegularize_h6e95ff9d_0_0;
    CData/*0:0*/ __VdfgRegularize_h6e95ff9d_0_1;
    CData/*0:0*/ __VdfgRegularize_h6e95ff9d_0_2;
    CData/*0:0*/ __VdfgRegularize_h6e95ff9d_0_3;
    CData/*0:0*/ __VstlFirstIteration;
    CData/*0:0*/ __VstlPhaseResult;
    CData/*0:0*/ __VactPhaseResult;
    CData/*0:0*/ __VinactPhaseResult;
    CData/*0:0*/ __VnbaPhaseResult;
    SData/*8:0*/ tb_cla__DOT__expected;
    IData/*31:0*/ tb_cla__DOT__ai;
    IData/*31:0*/ tb_cla__DOT__bi;
    IData/*31:0*/ tb_cla__DOT__ci;
    IData/*31:0*/ tb_cla__DOT__errors;
    IData/*31:0*/ __VactIterCount;
    IData/*31:0*/ __VinactIterCount;
    IData/*31:0*/ __Vi;
    VlUnpacked<QData/*63:0*/, 1> __VstlTriggered;
    VlUnpacked<QData/*63:0*/, 1> __VactTriggered;
    VlUnpacked<QData/*63:0*/, 1> __VactTriggeredAcc;
    VlUnpacked<QData/*63:0*/, 1> __VnbaTriggered;
    VlUnpacked<CData/*0:0*/, 5> __Vm_traceActivity;
    VlDelayScheduler __VdlySched;

    // INTERNAL VARIABLES
    Vtb_cla__Syms* vlSymsp;
    const char* vlNamep;

    // CONSTRUCTORS
    Vtb_cla___024root(Vtb_cla__Syms* symsp, const char* namep);
    ~Vtb_cla___024root();
    VL_UNCOPYABLE(Vtb_cla___024root);

    // INTERNAL METHODS
    void __Vconfigure(bool first);
};


#endif  // guard
