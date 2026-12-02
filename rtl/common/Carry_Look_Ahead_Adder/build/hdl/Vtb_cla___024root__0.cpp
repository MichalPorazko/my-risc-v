// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design implementation internals
// See Vtb_cla.h for the primary calling header

#include "Vtb_cla__pch.h"

VlCoroutine Vtb_cla___024root___eval_initial__TOP__Vtiming__0(Vtb_cla___024root* vlSelf);
VlCoroutine Vtb_cla___024root___eval_initial__TOP__Vtiming__1(Vtb_cla___024root* vlSelf);

void Vtb_cla___024root___eval_initial(Vtb_cla___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_cla___024root___eval_initial\n"); );
    Vtb_cla__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    Vtb_cla___024root___eval_initial__TOP__Vtiming__0(vlSelf);
    vlSelfRef.__Vm_traceActivity[1U] = 1U;
    Vtb_cla___024root___eval_initial__TOP__Vtiming__1(vlSelf);
}

VlCoroutine Vtb_cla___024root___eval_initial__TOP__Vtiming__0(Vtb_cla___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_cla___024root___eval_initial__TOP__Vtiming__0\n"); );
    Vtb_cla__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    vlSymsp->_vm_contextp__->dumpfile("build/traces/tb_cla.fst"s);
    vlSymsp->_traceDumpOpen();
    co_await vlSelfRef.__VdlySched.delay(0x00000000000003e8ULL, 
                                         nullptr, "/home/michal/asic/Verilog_projects/Adders/Carry_Look_Ahead_Adder/tests/tb_cla.v", 
                                         7);
    co_return;
}

VlCoroutine Vtb_cla___024root___eval_initial__TOP__Vtiming__1(Vtb_cla___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_cla___024root___eval_initial__TOP__Vtiming__1\n"); );
    Vtb_cla__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    vlSelfRef.tb_cla__DOT__errors = 0U;
    vlSelfRef.tb_cla__DOT__ai = 0U;
    while (VL_GTS_III(32, 0x00000100U, vlSelfRef.tb_cla__DOT__ai)) {
        vlSelfRef.tb_cla__DOT__bi = 0U;
        while (VL_GTS_III(32, 0x00000100U, vlSelfRef.tb_cla__DOT__bi)) {
            vlSelfRef.tb_cla__DOT__ci = 0U;
            while (VL_GTS_III(32, 2U, vlSelfRef.tb_cla__DOT__ci)) {
                vlSelfRef.tb_cla__DOT__a = (0x000000ffU 
                                            & vlSelfRef.tb_cla__DOT__ai);
                vlSelfRef.tb_cla__DOT__b = (0x000000ffU 
                                            & vlSelfRef.tb_cla__DOT__bi);
                vlSelfRef.tb_cla__DOT__cin = (1U & vlSelfRef.tb_cla__DOT__ci);
                co_await vlSelfRef.__VdlySched.delay(0x00000000000003e8ULL, 
                                                     nullptr, 
                                                     "/home/michal/asic/Verilog_projects/Adders/Carry_Look_Ahead_Adder/tests/tb_cla.v", 
                                                     30);
                vlSelfRef.__Vm_traceActivity[2U] = 1U;
                vlSelfRef.tb_cla__DOT__expected = (0x000001ffU 
                                                   & (((IData)(vlSelfRef.tb_cla__DOT__a) 
                                                       + (IData)(vlSelfRef.tb_cla__DOT__b)) 
                                                      + (IData)(vlSelfRef.tb_cla__DOT__cin)));
                if (VL_UNLIKELY((((((((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__gen_tree__DOT__gen_group__BRA__1__KET____DOT__u_group__DOT__cin) 
                                      & (0xf0U == (0xf0U 
                                                   & (IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__p)))) 
                                     | (IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__gen_tree__DOT__gen_group__BRA__1__KET____DOT__u_group__DOT__G)) 
                                    << 8U) | (IData)(vlSelfRef.tb_cla__DOT__dut__DOT__sum)) 
                                  != (IData)(vlSelfRef.tb_cla__DOT__expected))))) {
                    VL_WRITEF_NX("CLA mismatch a=%h b=%h cin=%b got=%h expected=%h\n",5
                                 , '#',8,vlSelfRef.tb_cla__DOT__a
                                 , '#',8,(IData)(vlSelfRef.tb_cla__DOT__b)
                                 , '#',1,vlSelfRef.tb_cla__DOT__cin
                                 , '#',9,(((((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__gen_tree__DOT__gen_group__BRA__1__KET____DOT__u_group__DOT__cin) 
                                             & (0xf0U 
                                                == 
                                                (0xf0U 
                                                 & (IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__p)))) 
                                            | (IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__gen_tree__DOT__gen_group__BRA__1__KET____DOT__u_group__DOT__G)) 
                                           << 8U) | (IData)(vlSelfRef.tb_cla__DOT__dut__DOT__sum))
                                 , '#',9,(IData)(vlSelfRef.tb_cla__DOT__expected));
                    vlSelfRef.tb_cla__DOT__errors = 
                        ((IData)(1U) + vlSelfRef.tb_cla__DOT__errors);
                }
                vlSelfRef.tb_cla__DOT__ci = ((IData)(1U) 
                                             + vlSelfRef.tb_cla__DOT__ci);
            }
            vlSelfRef.tb_cla__DOT__bi = ((IData)(1U) 
                                         + vlSelfRef.tb_cla__DOT__bi);
        }
        vlSelfRef.tb_cla__DOT__ai = ((IData)(1U) + vlSelfRef.tb_cla__DOT__ai);
    }
    VL_WRITEF_NX("tb_cla PASS: 131072 exhaustive cases\n",0);
    VL_FINISH_MT("/home/michal/asic/Verilog_projects/Adders/Carry_Look_Ahead_Adder/tests/tb_cla.v", 40, "");
    vlSelfRef.__Vm_traceActivity[2U] = 1U;
    co_return;
}

void Vtb_cla___024root___eval_triggers_vec__act(Vtb_cla___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_cla___024root___eval_triggers_vec__act\n"); );
    Vtb_cla__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    vlSelfRef.__VactTriggered[0U] = (QData)((IData)(vlSelfRef.__VdlySched.awaitingCurrentTime()));
}

bool Vtb_cla___024root___trigger_anySet__act(const VlUnpacked<QData/*63:0*/, 1> &in) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_cla___024root___trigger_anySet__act\n"); );
    // Locals
    IData/*31:0*/ n;
    // Body
    n = 0U;
    do {
        if (in[n]) {
            return (1U);
        }
        n = ((IData)(1U) + n);
    } while ((1U > n));
    return (0U);
}

void Vtb_cla___024root___act_sequent__TOP__0(Vtb_cla___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_cla___024root___act_sequent__TOP__0\n"); );
    Vtb_cla__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__g = 
        ((IData)(vlSelfRef.tb_cla__DOT__a) & (IData)(vlSelfRef.tb_cla__DOT__b));
    vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__p = 
        ((IData)(vlSelfRef.tb_cla__DOT__a) ^ (IData)(vlSelfRef.tb_cla__DOT__b));
    vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__gen_tree__DOT__gen_group__BRA__1__KET____DOT__u_group__DOT__G 
        = (1U & (((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__g) 
                  >> 7U) | ((((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__p) 
                              >> 7U) & ((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__g) 
                                        >> 6U)) | ((IData)(
                                                           (((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__g) 
                                                             >> 4U) 
                                                            & (0xe0U 
                                                               == 
                                                               (0xe0U 
                                                                & (IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__p))))) 
                                                   | (IData)(
                                                             ((0xc0U 
                                                               == 
                                                               (0xc0U 
                                                                & (IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__p))) 
                                                              & ((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__g) 
                                                                 >> 5U)))))));
    vlSelfRef.__VdfgRegularize_h6e95ff9d_0_2 = (1U 
                                                & ((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__g) 
                                                   | ((IData)(vlSelfRef.tb_cla__DOT__cin) 
                                                      & (IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__p))));
    vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__gen_tree__DOT__gen_group__BRA__0__KET____DOT__u_group__DOT__G 
        = (1U & (((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__g) 
                  >> 3U) | ((((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__p) 
                              >> 3U) & ((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__g) 
                                        >> 2U)) | (
                                                   ((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__g) 
                                                    & (0x0eU 
                                                       == 
                                                       (0x0eU 
                                                        & (IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__p)))) 
                                                   | (IData)(
                                                             ((0x0cU 
                                                               == 
                                                               (0x0cU 
                                                                & (IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__p))) 
                                                              & ((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__g) 
                                                                 >> 1U)))))));
    vlSelfRef.__VdfgRegularize_h6e95ff9d_0_1 = (1U 
                                                & (((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__g) 
                                                    >> 1U) 
                                                   | (((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__p) 
                                                       >> 1U) 
                                                      & (IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_2))));
    vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__gen_tree__DOT__gen_group__BRA__1__KET____DOT__u_group__DOT__cin 
        = (((IData)(vlSelfRef.tb_cla__DOT__cin) & (0x0000000fU 
                                                   == 
                                                   (0x0000000fU 
                                                    & (IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__p)))) 
           | (IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__gen_tree__DOT__gen_group__BRA__0__KET____DOT__u_group__DOT__G));
    vlSelfRef.__VdfgRegularize_h6e95ff9d_0_3 = (1U 
                                                & (((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__g) 
                                                    >> 4U) 
                                                   | (((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__p) 
                                                       >> 4U) 
                                                      & (IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__gen_tree__DOT__gen_group__BRA__1__KET____DOT__u_group__DOT__cin))));
    vlSelfRef.__VdfgRegularize_h6e95ff9d_0_0 = (1U 
                                                & (((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__g) 
                                                    >> 5U) 
                                                   | (((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__p) 
                                                       >> 5U) 
                                                      & (IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_3))));
    vlSelfRef.tb_cla__DOT__dut__DOT__sum = ((((((2U 
                                                 & (((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__g) 
                                                     >> 5U) 
                                                    | (((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__p) 
                                                        >> 5U) 
                                                       & ((IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_0) 
                                                          << 1U)))) 
                                                | (IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_0)) 
                                               << 6U) 
                                              | (((IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_3) 
                                                  << 5U) 
                                                 | ((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__gen_tree__DOT__gen_group__BRA__1__KET____DOT__u_group__DOT__cin) 
                                                    << 4U))) 
                                             | ((((2U 
                                                   & (((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__g) 
                                                       >> 1U) 
                                                      | (((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__p) 
                                                          >> 1U) 
                                                         & ((IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_1) 
                                                            << 1U)))) 
                                                  | (IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_1)) 
                                                 << 2U) 
                                                | (((IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_2) 
                                                    << 1U) 
                                                   | (IData)(vlSelfRef.tb_cla__DOT__cin)))) 
                                            ^ (IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__p));
}

void Vtb_cla___024root___eval_act(Vtb_cla___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_cla___024root___eval_act\n"); );
    Vtb_cla__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    if ((1ULL & vlSelfRef.__VactTriggered[0U])) {
        Vtb_cla___024root___act_sequent__TOP__0(vlSelf);
        vlSelfRef.__Vm_traceActivity[3U] = 1U;
    }
}

void Vtb_cla___024root___eval_nba(Vtb_cla___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_cla___024root___eval_nba\n"); );
    Vtb_cla__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    if ((1ULL & vlSelfRef.__VnbaTriggered[0U])) {
        Vtb_cla___024root___act_sequent__TOP__0(vlSelf);
        vlSelfRef.__Vm_traceActivity[4U] = 1U;
    }
}

void Vtb_cla___024root___timing_resume(Vtb_cla___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_cla___024root___timing_resume\n"); );
    Vtb_cla__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    if ((1ULL & vlSelfRef.__VactTriggered[0U])) {
        vlSelfRef.__VdlySched.resume();
    }
}

void Vtb_cla___024root___trigger_orInto__act_vec_vec(VlUnpacked<QData/*63:0*/, 1> &out, const VlUnpacked<QData/*63:0*/, 1> &in) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_cla___024root___trigger_orInto__act_vec_vec\n"); );
    // Locals
    IData/*31:0*/ n;
    // Body
    n = 0U;
    do {
        out[n] = (out[n] | in[n]);
        n = ((IData)(1U) + n);
    } while ((0U >= n));
}

#ifdef VL_DEBUG
VL_ATTR_COLD void Vtb_cla___024root___dump_triggers__act(const VlUnpacked<QData/*63:0*/, 1> &triggers, const std::string &tag);
#endif  // VL_DEBUG

bool Vtb_cla___024root___eval_phase__act(Vtb_cla___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_cla___024root___eval_phase__act\n"); );
    Vtb_cla__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    CData/*0:0*/ __VactExecute;
    // Body
    Vtb_cla___024root___eval_triggers_vec__act(vlSelf);
    Vtb_cla___024root___trigger_orInto__act_vec_vec(vlSelfRef.__VactTriggered, vlSelfRef.__VactTriggeredAcc);
#ifdef VL_DEBUG
    if (VL_UNLIKELY(vlSymsp->_vm_contextp__->debug())) {
        Vtb_cla___024root___dump_triggers__act(vlSelfRef.__VactTriggered, "act"s);
    }
#endif
    Vtb_cla___024root___trigger_orInto__act_vec_vec(vlSelfRef.__VnbaTriggered, vlSelfRef.__VactTriggered);
    __VactExecute = Vtb_cla___024root___trigger_anySet__act(vlSelfRef.__VactTriggered);
    if (__VactExecute) {
        vlSelfRef.__VactTriggeredAcc.fill(0ULL);
        Vtb_cla___024root___timing_resume(vlSelf);
        Vtb_cla___024root___eval_act(vlSelf);
    }
    return (__VactExecute);
}

bool Vtb_cla___024root___eval_phase__inact(Vtb_cla___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_cla___024root___eval_phase__inact\n"); );
    Vtb_cla__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    CData/*0:0*/ __VinactExecute;
    // Body
    __VinactExecute = vlSelfRef.__VdlySched.awaitingZeroDelay();
    if (__VinactExecute) {
        VL_FATAL_MT("/home/michal/asic/Verilog_projects/Adders/Carry_Look_Ahead_Adder/tests/tb_cla.v", 2, "", "ZERODLY: Design Verilated with '--no-sched-zero-delay', but #0 delay executed at runtime");
    }
    return (__VinactExecute);
}

void Vtb_cla___024root___trigger_clear__act(VlUnpacked<QData/*63:0*/, 1> &out) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_cla___024root___trigger_clear__act\n"); );
    // Locals
    IData/*31:0*/ n;
    // Body
    n = 0U;
    do {
        out[n] = 0ULL;
        n = ((IData)(1U) + n);
    } while ((1U > n));
}

bool Vtb_cla___024root___eval_phase__nba(Vtb_cla___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_cla___024root___eval_phase__nba\n"); );
    Vtb_cla__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    CData/*0:0*/ __VnbaExecute;
    // Body
    __VnbaExecute = Vtb_cla___024root___trigger_anySet__act(vlSelfRef.__VnbaTriggered);
    if (__VnbaExecute) {
        Vtb_cla___024root___eval_nba(vlSelf);
        Vtb_cla___024root___trigger_clear__act(vlSelfRef.__VnbaTriggered);
    }
    return (__VnbaExecute);
}

void Vtb_cla___024root___eval(Vtb_cla___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_cla___024root___eval\n"); );
    Vtb_cla__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    IData/*31:0*/ __VnbaIterCount;
    // Body
    __VnbaIterCount = 0U;
    do {
        if (VL_UNLIKELY(((0x00002710U < __VnbaIterCount)))) {
#ifdef VL_DEBUG
            Vtb_cla___024root___dump_triggers__act(vlSelfRef.__VnbaTriggered, "nba"s);
#endif
            VL_FATAL_MT("/home/michal/asic/Verilog_projects/Adders/Carry_Look_Ahead_Adder/tests/tb_cla.v", 2, "", "DIDNOTCONVERGE: NBA region did not converge after '--converge-limit' of 10000 tries");
        }
        __VnbaIterCount = ((IData)(1U) + __VnbaIterCount);
        vlSelfRef.__VinactIterCount = 0U;
        do {
            if (VL_UNLIKELY(((0x00002710U < vlSelfRef.__VinactIterCount)))) {
                VL_FATAL_MT("/home/michal/asic/Verilog_projects/Adders/Carry_Look_Ahead_Adder/tests/tb_cla.v", 2, "", "DIDNOTCONVERGE: Inactive region did not converge after '--converge-limit' of 10000 tries");
            }
            vlSelfRef.__VinactIterCount = ((IData)(1U) 
                                           + vlSelfRef.__VinactIterCount);
            vlSelfRef.__VactIterCount = 0U;
            do {
                if (VL_UNLIKELY(((0x00002710U < vlSelfRef.__VactIterCount)))) {
#ifdef VL_DEBUG
                    Vtb_cla___024root___dump_triggers__act(vlSelfRef.__VactTriggered, "act"s);
#endif
                    VL_FATAL_MT("/home/michal/asic/Verilog_projects/Adders/Carry_Look_Ahead_Adder/tests/tb_cla.v", 2, "", "DIDNOTCONVERGE: Active region did not converge after '--converge-limit' of 10000 tries");
                }
                vlSelfRef.__VactIterCount = ((IData)(1U) 
                                             + vlSelfRef.__VactIterCount);
                vlSelfRef.__VactPhaseResult = Vtb_cla___024root___eval_phase__act(vlSelf);
            } while (vlSelfRef.__VactPhaseResult);
            vlSelfRef.__VinactPhaseResult = Vtb_cla___024root___eval_phase__inact(vlSelf);
        } while (vlSelfRef.__VinactPhaseResult);
        vlSelfRef.__VnbaPhaseResult = Vtb_cla___024root___eval_phase__nba(vlSelf);
    } while (vlSelfRef.__VnbaPhaseResult);
}

#ifdef VL_DEBUG
void Vtb_cla___024root___eval_debug_assertions(Vtb_cla___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_cla___024root___eval_debug_assertions\n"); );
    Vtb_cla__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
}
#endif  // VL_DEBUG
