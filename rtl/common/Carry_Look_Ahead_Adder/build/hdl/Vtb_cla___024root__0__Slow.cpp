// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design implementation internals
// See Vtb_cla.h for the primary calling header

#include "Vtb_cla__pch.h"

VL_ATTR_COLD void Vtb_cla___024root___eval_static(Vtb_cla___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_cla___024root___eval_static\n"); );
    Vtb_cla__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    do {
        vlSelfRef.__VactTriggeredAcc[vlSelfRef.__Vi] 
            = vlSelfRef.__VactTriggered[vlSelfRef.__Vi];
        vlSelfRef.__Vi = ((IData)(1U) + vlSelfRef.__Vi);
    } while ((0U >= vlSelfRef.__Vi));
}

VL_ATTR_COLD void Vtb_cla___024root___eval_final(Vtb_cla___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_cla___024root___eval_final\n"); );
    Vtb_cla__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
}

#ifdef VL_DEBUG
VL_ATTR_COLD void Vtb_cla___024root___dump_triggers__stl(const VlUnpacked<QData/*63:0*/, 1> &triggers, const std::string &tag);
#endif  // VL_DEBUG
VL_ATTR_COLD bool Vtb_cla___024root___eval_phase__stl(Vtb_cla___024root* vlSelf);

VL_ATTR_COLD void Vtb_cla___024root___eval_settle(Vtb_cla___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_cla___024root___eval_settle\n"); );
    Vtb_cla__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    IData/*31:0*/ __VstlIterCount;
    // Body
    __VstlIterCount = 0U;
    vlSelfRef.__VstlFirstIteration = 1U;
    do {
        if (VL_UNLIKELY(((0x00002710U < __VstlIterCount)))) {
#ifdef VL_DEBUG
            Vtb_cla___024root___dump_triggers__stl(vlSelfRef.__VstlTriggered, "stl"s);
#endif
            VL_FATAL_MT("/home/michal/asic/Verilog_projects/Adders/Carry_Look_Ahead_Adder/tests/tb_cla.v", 2, "", "DIDNOTCONVERGE: Settle region did not converge after '--converge-limit' of 10000 tries");
        }
        __VstlIterCount = ((IData)(1U) + __VstlIterCount);
        vlSelfRef.__VstlPhaseResult = Vtb_cla___024root___eval_phase__stl(vlSelf);
        vlSelfRef.__VstlFirstIteration = 0U;
    } while (vlSelfRef.__VstlPhaseResult);
}

VL_ATTR_COLD void Vtb_cla___024root___eval_triggers_vec__stl(Vtb_cla___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_cla___024root___eval_triggers_vec__stl\n"); );
    Vtb_cla__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    vlSelfRef.__VstlTriggered[0U] = ((0xfffffffffffffffeULL 
                                      & vlSelfRef.__VstlTriggered[0U]) 
                                     | (IData)((IData)(vlSelfRef.__VstlFirstIteration)));
}

VL_ATTR_COLD bool Vtb_cla___024root___trigger_anySet__stl(const VlUnpacked<QData/*63:0*/, 1> &in);

#ifdef VL_DEBUG
VL_ATTR_COLD void Vtb_cla___024root___dump_triggers__stl(const VlUnpacked<QData/*63:0*/, 1> &triggers, const std::string &tag) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_cla___024root___dump_triggers__stl\n"); );
    // Body
    if ((1U & (~ (IData)(Vtb_cla___024root___trigger_anySet__stl(triggers))))) {
        VL_DBG_MSGS("         No '" + tag + "' region triggers active\n");
    }
    if ((1U & (IData)(triggers[0U]))) {
        VL_DBG_MSGS("         '" + tag + "' region trigger index 0 is active: Internal 'stl' trigger - first iteration\n");
    }
}
#endif  // VL_DEBUG

VL_ATTR_COLD bool Vtb_cla___024root___trigger_anySet__stl(const VlUnpacked<QData/*63:0*/, 1> &in) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_cla___024root___trigger_anySet__stl\n"); );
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

void Vtb_cla___024root___act_sequent__TOP__0(Vtb_cla___024root* vlSelf);
VL_ATTR_COLD void Vtb_cla___024root____Vm_traceActivitySetAll(Vtb_cla___024root* vlSelf);

VL_ATTR_COLD void Vtb_cla___024root___eval_stl(Vtb_cla___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_cla___024root___eval_stl\n"); );
    Vtb_cla__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    if ((1ULL & vlSelfRef.__VstlTriggered[0U])) {
        Vtb_cla___024root___act_sequent__TOP__0(vlSelf);
        Vtb_cla___024root____Vm_traceActivitySetAll(vlSelf);
    }
}

VL_ATTR_COLD bool Vtb_cla___024root___eval_phase__stl(Vtb_cla___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_cla___024root___eval_phase__stl\n"); );
    Vtb_cla__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    CData/*0:0*/ __VstlExecute;
    // Body
    Vtb_cla___024root___eval_triggers_vec__stl(vlSelf);
#ifdef VL_DEBUG
    if (VL_UNLIKELY(vlSymsp->_vm_contextp__->debug())) {
        Vtb_cla___024root___dump_triggers__stl(vlSelfRef.__VstlTriggered, "stl"s);
    }
#endif
    __VstlExecute = Vtb_cla___024root___trigger_anySet__stl(vlSelfRef.__VstlTriggered);
    if (__VstlExecute) {
        Vtb_cla___024root___eval_stl(vlSelf);
    }
    return (__VstlExecute);
}

bool Vtb_cla___024root___trigger_anySet__act(const VlUnpacked<QData/*63:0*/, 1> &in);

#ifdef VL_DEBUG
VL_ATTR_COLD void Vtb_cla___024root___dump_triggers__act(const VlUnpacked<QData/*63:0*/, 1> &triggers, const std::string &tag) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_cla___024root___dump_triggers__act\n"); );
    // Body
    if ((1U & (~ (IData)(Vtb_cla___024root___trigger_anySet__act(triggers))))) {
        VL_DBG_MSGS("         No '" + tag + "' region triggers active\n");
    }
    if ((1U & (IData)(triggers[0U]))) {
        VL_DBG_MSGS("         '" + tag + "' region trigger index 0 is active: @([true] __VdlySched.awaitingCurrentTime())\n");
    }
}
#endif  // VL_DEBUG

VL_ATTR_COLD void Vtb_cla___024root____Vm_traceActivitySetAll(Vtb_cla___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_cla___024root____Vm_traceActivitySetAll\n"); );
    Vtb_cla__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    vlSelfRef.__Vm_traceActivity[0U] = 1U;
    vlSelfRef.__Vm_traceActivity[1U] = 1U;
    vlSelfRef.__Vm_traceActivity[2U] = 1U;
    vlSelfRef.__Vm_traceActivity[3U] = 1U;
    vlSelfRef.__Vm_traceActivity[4U] = 1U;
}

VL_ATTR_COLD void Vtb_cla___024root___ctor_var_reset(Vtb_cla___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_cla___024root___ctor_var_reset\n"); );
    Vtb_cla__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    const uint64_t __VscopeHash = VL_MURMUR64_HASH(vlSelf->vlNamep);
    vlSelf->tb_cla__DOT__a = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 449944542640668990ull);
    vlSelf->tb_cla__DOT__b = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 368986890961576855ull);
    vlSelf->tb_cla__DOT__cin = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 13830054740474572285ull);
    vlSelf->tb_cla__DOT__expected = VL_SCOPED_RAND_RESET_I(9, __VscopeHash, 9278461505736688407ull);
    vlSelf->tb_cla__DOT__ai = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 13326348314090829508ull);
    vlSelf->tb_cla__DOT__bi = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 7440139678319462996ull);
    vlSelf->tb_cla__DOT__ci = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 14658867094189707068ull);
    vlSelf->tb_cla__DOT__errors = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 15872334649569327708ull);
    vlSelf->tb_cla__DOT__dut__DOT__sum = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 12674032618291244137ull);
    vlSelf->tb_cla__DOT__dut__DOT__tree__DOT__g = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 10828804953104928691ull);
    vlSelf->tb_cla__DOT__dut__DOT__tree__DOT__p = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 2284815285810960117ull);
    vlSelf->tb_cla__DOT__dut__DOT__tree__DOT__gen_tree__DOT__gen_group__BRA__0__KET____DOT__u_group__DOT__G = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 16173861813951441959ull);
    vlSelf->tb_cla__DOT__dut__DOT__tree__DOT__gen_tree__DOT__gen_group__BRA__1__KET____DOT__u_group__DOT__cin = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 6342267902039403596ull);
    vlSelf->tb_cla__DOT__dut__DOT__tree__DOT__gen_tree__DOT__gen_group__BRA__1__KET____DOT__u_group__DOT__G = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 14897439277414658706ull);
    vlSelf->__VdfgRegularize_h6e95ff9d_0_0 = 0;
    vlSelf->__VdfgRegularize_h6e95ff9d_0_1 = 0;
    vlSelf->__VdfgRegularize_h6e95ff9d_0_2 = 0;
    vlSelf->__VdfgRegularize_h6e95ff9d_0_3 = 0;
    for (int __Vi0 = 0; __Vi0 < 1; ++__Vi0) {
        vlSelf->__VstlTriggered[__Vi0] = 0;
    }
    for (int __Vi0 = 0; __Vi0 < 1; ++__Vi0) {
        vlSelf->__VactTriggered[__Vi0] = 0;
    }
    for (int __Vi0 = 0; __Vi0 < 1; ++__Vi0) {
        vlSelf->__VactTriggeredAcc[__Vi0] = 0;
    }
    for (int __Vi0 = 0; __Vi0 < 1; ++__Vi0) {
        vlSelf->__VnbaTriggered[__Vi0] = 0;
    }
    vlSelf->__Vi = 0;
    for (int __Vi0 = 0; __Vi0 < 5; ++__Vi0) {
        vlSelf->__Vm_traceActivity[__Vi0] = 0;
    }
}
