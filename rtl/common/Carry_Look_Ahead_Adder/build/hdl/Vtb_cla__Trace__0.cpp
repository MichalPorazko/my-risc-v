// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Tracing implementation internals

#include "verilated_fst_c.h"
#include "Vtb_cla__Syms.h"


void Vtb_cla___024root__trace_chg_0_sub_0(Vtb_cla___024root* vlSelf, VerilatedFst::Buffer* bufp);

void Vtb_cla___024root__trace_chg_0(void* voidSelf, VerilatedFst::Buffer* bufp) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_cla___024root__trace_chg_0\n"); );
    // Body
    Vtb_cla___024root* const __restrict vlSelf VL_ATTR_UNUSED = static_cast<Vtb_cla___024root*>(voidSelf);
    Vtb_cla__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    if (VL_UNLIKELY(!vlSymsp->__Vm_activity)) return;
    Vtb_cla___024root__trace_chg_0_sub_0((&vlSymsp->TOP), bufp);
}

void Vtb_cla___024root__trace_chg_0_sub_0(Vtb_cla___024root* vlSelf, VerilatedFst::Buffer* bufp) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_cla___024root__trace_chg_0_sub_0\n"); );
    Vtb_cla__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    uint32_t* const oldp VL_ATTR_UNUSED = bufp->oldp(vlSymsp->__Vm_baseCode + 0);
    if (VL_UNLIKELY(((vlSelfRef.__Vm_traceActivity[1U] 
                      | vlSelfRef.__Vm_traceActivity[2U])))) {
        bufp->chgCData(oldp+0,(vlSelfRef.tb_cla__DOT__a),8);
        bufp->chgCData(oldp+1,(vlSelfRef.tb_cla__DOT__b),8);
        bufp->chgBit(oldp+2,(vlSelfRef.tb_cla__DOT__cin));
        bufp->chgSData(oldp+3,(vlSelfRef.tb_cla__DOT__expected),9);
        bufp->chgIData(oldp+4,(vlSelfRef.tb_cla__DOT__ai),32);
        bufp->chgIData(oldp+5,(vlSelfRef.tb_cla__DOT__bi),32);
        bufp->chgIData(oldp+6,(vlSelfRef.tb_cla__DOT__ci),32);
        bufp->chgIData(oldp+7,(vlSelfRef.tb_cla__DOT__errors),32);
    }
    if (VL_UNLIKELY(((vlSelfRef.__Vm_traceActivity[3U] 
                      | vlSelfRef.__Vm_traceActivity[4U])))) {
        bufp->chgBit(oldp+8,((((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__gen_tree__DOT__gen_group__BRA__1__KET____DOT__u_group__DOT__cin) 
                               & (0xf0U == (0xf0U & (IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__p)))) 
                              | (IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__gen_tree__DOT__gen_group__BRA__1__KET____DOT__u_group__DOT__G))));
        bufp->chgCData(oldp+9,(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__g),8);
        bufp->chgCData(oldp+10,(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__p),8);
        bufp->chgBit(oldp+11,((((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__gen_tree__DOT__gen_group__BRA__0__KET____DOT__u_group__DOT__G) 
                                & (0xf0U == (0xf0U 
                                             & (IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__p)))) 
                               | (IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__gen_tree__DOT__gen_group__BRA__1__KET____DOT__u_group__DOT__G))));
        bufp->chgBit(oldp+12,((0x000000ffU == (IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__p))));
        bufp->chgCData(oldp+13,((((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__gen_tree__DOT__gen_group__BRA__1__KET____DOT__u_group__DOT__G) 
                                  << 1U) | (IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__gen_tree__DOT__gen_group__BRA__0__KET____DOT__u_group__DOT__G))),2);
        bufp->chgCData(oldp+14,((((0x0000000fU == (0x0000000fU 
                                                   & ((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__p) 
                                                      >> 4U))) 
                                  << 1U) | (0x0000000fU 
                                            == (0x0000000fU 
                                                & (IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__p))))),2);
        bufp->chgCData(oldp+15,((0x0000000fU & (IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__p))),4);
        bufp->chgCData(oldp+16,((0x0000000fU & (IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__g))),4);
        bufp->chgBit(oldp+17,((0x0000000fU == (0x0000000fU 
                                               & (IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__p)))));
        bufp->chgBit(oldp+18,(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__gen_tree__DOT__gen_group__BRA__0__KET____DOT__u_group__DOT__G));
        bufp->chgCData(oldp+19,(((((((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__gen_tree__DOT__gen_group__BRA__1__KET____DOT__u_group__DOT__cin) 
                                     & (0xf0U == (0xf0U 
                                                  & (IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__p)))) 
                                    | (IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__gen_tree__DOT__gen_group__BRA__1__KET____DOT__u_group__DOT__G)) 
                                   << 4U) | (((2U & 
                                               (((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__g) 
                                                 >> 5U) 
                                                | (((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__p) 
                                                    >> 5U) 
                                                   & ((IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_0) 
                                                      << 1U)))) 
                                              | (IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_0)) 
                                             << 2U)) 
                                 | (((IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_3) 
                                     << 1U) | (IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__gen_tree__DOT__gen_group__BRA__1__KET____DOT__u_group__DOT__cin)))),5);
        bufp->chgCData(oldp+20,((0x0000000fU & ((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__p) 
                                                >> 4U))),4);
        bufp->chgCData(oldp+21,((0x0000000fU & ((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__g) 
                                                >> 4U))),4);
        bufp->chgBit(oldp+22,(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__gen_tree__DOT__gen_group__BRA__1__KET____DOT__u_group__DOT__cin));
        bufp->chgBit(oldp+23,((0x0000000fU == (0x0000000fU 
                                               & ((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__p) 
                                                  >> 4U)))));
        bufp->chgBit(oldp+24,(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__gen_tree__DOT__gen_group__BRA__1__KET____DOT__u_group__DOT__G));
    }
    bufp->chgCData(oldp+25,(((((((2U & (((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__g) 
                                         >> 5U) | (
                                                   ((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__p) 
                                                    >> 5U) 
                                                   & ((IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_0) 
                                                      << 1U)))) 
                                 | (IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_0)) 
                                << 6U) | (((IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_3) 
                                           << 5U) | 
                                          ((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__gen_tree__DOT__gen_group__BRA__1__KET____DOT__u_group__DOT__cin) 
                                           << 4U))) 
                              | ((((2U & (((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__g) 
                                           >> 1U) | 
                                          (((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__p) 
                                            >> 1U) 
                                           & ((IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_1) 
                                              << 1U)))) 
                                   | (IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_1)) 
                                  << 2U) | (((IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_2) 
                                             << 1U) 
                                            | (IData)(vlSelfRef.tb_cla__DOT__cin)))) 
                             ^ (IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__p))),8);
    bufp->chgSData(oldp+26,(((((((((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__gen_tree__DOT__gen_group__BRA__1__KET____DOT__u_group__DOT__cin) 
                                   & (0xf0U == (0xf0U 
                                                & (IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__p)))) 
                                  | (IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__gen_tree__DOT__gen_group__BRA__1__KET____DOT__u_group__DOT__G)) 
                                 << 4U) | (((2U & (
                                                   ((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__g) 
                                                    >> 5U) 
                                                   | (((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__p) 
                                                       >> 5U) 
                                                      & ((IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_0) 
                                                         << 1U)))) 
                                            | (IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_0)) 
                                           << 2U)) 
                               | (((IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_3) 
                                   << 1U) | (IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__gen_tree__DOT__gen_group__BRA__1__KET____DOT__u_group__DOT__cin))) 
                              << 4U) | ((((2U & (((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__g) 
                                                  >> 1U) 
                                                 | (((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__p) 
                                                     >> 1U) 
                                                    & ((IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_1) 
                                                       << 1U)))) 
                                          | (IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_1)) 
                                         << 2U) | (
                                                   ((IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_2) 
                                                    << 1U) 
                                                   | (IData)(vlSelfRef.tb_cla__DOT__cin))))),9);
    bufp->chgCData(oldp+27,((((((IData)(vlSelfRef.tb_cla__DOT__cin) 
                                & (0x000000ffU == (IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__p))) 
                               | (((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__gen_tree__DOT__gen_group__BRA__0__KET____DOT__u_group__DOT__G) 
                                   & (0xf0U == (0xf0U 
                                                & (IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__p)))) 
                                  | (IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__gen_tree__DOT__gen_group__BRA__1__KET____DOT__u_group__DOT__G))) 
                              << 2U) | (((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__gen_tree__DOT__gen_group__BRA__1__KET____DOT__u_group__DOT__cin) 
                                         << 1U) | (IData)(vlSelfRef.tb_cla__DOT__cin)))),3);
    bufp->chgCData(oldp+28,(((((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__gen_tree__DOT__gen_group__BRA__1__KET____DOT__u_group__DOT__cin) 
                               << 4U) | (((2U & (((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__g) 
                                                  >> 1U) 
                                                 | (((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__p) 
                                                     >> 1U) 
                                                    & ((IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_1) 
                                                       << 1U)))) 
                                          | (IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_1)) 
                                         << 2U)) | 
                             (((IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_2) 
                               << 1U) | (IData)(vlSelfRef.tb_cla__DOT__cin)))),5);
}

void Vtb_cla___024root__trace_cleanup(void* voidSelf, VerilatedFst* /*unused*/) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_cla___024root__trace_cleanup\n"); );
    // Body
    Vtb_cla___024root* const __restrict vlSelf VL_ATTR_UNUSED = static_cast<Vtb_cla___024root*>(voidSelf);
    Vtb_cla__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    vlSymsp->__Vm_activity = false;
    vlSymsp->TOP.__Vm_traceActivity[0U] = 0U;
    vlSymsp->TOP.__Vm_traceActivity[1U] = 0U;
    vlSymsp->TOP.__Vm_traceActivity[2U] = 0U;
    vlSymsp->TOP.__Vm_traceActivity[3U] = 0U;
    vlSymsp->TOP.__Vm_traceActivity[4U] = 0U;
}
