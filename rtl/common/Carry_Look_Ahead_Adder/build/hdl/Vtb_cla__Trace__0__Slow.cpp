// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Tracing implementation internals

#include "verilated_fst_c.h"
#include "Vtb_cla__Syms.h"


VL_ATTR_COLD void Vtb_cla___024root__trace_init_sub__TOP__0(Vtb_cla___024root* vlSelf, VerilatedFst* tracep) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_cla___024root__trace_init_sub__TOP__0\n"); );
    Vtb_cla__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    const int c = vlSymsp->__Vm_baseCode;
    VL_TRACE_PUSH_PREFIX(tracep, "tb_cla", VerilatedTracePrefixType::SCOPE_MODULE, 0, 0);
    VL_TRACE_DECL_BUS(tracep,c+29,0,"BIT_WIDTH",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::PARAMETER, VerilatedTraceSigType::LOGIC, 31,0);
    VL_TRACE_DECL_BUS(tracep,c+30,0,"GROUP_SIZE",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::PARAMETER, VerilatedTraceSigType::LOGIC, 31,0);
    VL_TRACE_DECL_BUS(tracep,c+31,0,"LIMIT",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::PARAMETER, VerilatedTraceSigType::LOGIC, 31,0);
    VL_TRACE_DECL_BUS(tracep,c+0,0,"a",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, 7,0);
    VL_TRACE_DECL_BUS(tracep,c+1,0,"b",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, 7,0);
    VL_TRACE_DECL_BIT(tracep,c+2,0,"cin",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC);
    VL_TRACE_DECL_BUS(tracep,c+25,0,"sum",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, 7,0);
    VL_TRACE_DECL_BIT(tracep,c+8,0,"carry",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC);
    VL_TRACE_DECL_BUS(tracep,c+3,0,"expected",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC, 8,0);
    VL_TRACE_DECL_BUS(tracep,c+4,0,"ai",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::INTEGER, 31,0);
    VL_TRACE_DECL_BUS(tracep,c+5,0,"bi",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::INTEGER, 31,0);
    VL_TRACE_DECL_BUS(tracep,c+6,0,"ci",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::INTEGER, 31,0);
    VL_TRACE_DECL_BUS(tracep,c+7,0,"errors",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::INTEGER, 31,0);
    VL_TRACE_PUSH_PREFIX(tracep, "dut", VerilatedTracePrefixType::SCOPE_MODULE, 0, 0);
    VL_TRACE_DECL_BUS(tracep,c+29,0,"BIT_WIDTH",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::PARAMETER, VerilatedTraceSigType::LOGIC, 31,0);
    VL_TRACE_DECL_BUS(tracep,c+30,0,"GROUP_SIZE",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::PARAMETER, VerilatedTraceSigType::LOGIC, 31,0);
    VL_TRACE_DECL_BUS(tracep,c+0,0,"a",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, 7,0);
    VL_TRACE_DECL_BUS(tracep,c+1,0,"b",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, 7,0);
    VL_TRACE_DECL_BIT(tracep,c+2,0,"cin",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC);
    VL_TRACE_DECL_BUS(tracep,c+25,0,"sum",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, 7,0);
    VL_TRACE_DECL_BIT(tracep,c+8,0,"carry",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC);
    VL_TRACE_DECL_BUS(tracep,c+26,0,"carry_internal",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, 8,0);
    VL_TRACE_DECL_BUS(tracep,c+9,0,"g",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, 7,0);
    VL_TRACE_DECL_BUS(tracep,c+10,0,"p",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, 7,0);
    VL_TRACE_DECL_BIT(tracep,c+11,0,"G",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC);
    VL_TRACE_DECL_BIT(tracep,c+12,0,"P",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC);
    VL_TRACE_PUSH_PREFIX(tracep, "tree", VerilatedTracePrefixType::SCOPE_MODULE, 0, 0);
    VL_TRACE_DECL_BUS(tracep,c+29,0,"BIT_WIDTH",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::PARAMETER, VerilatedTraceSigType::LOGIC, 31,0);
    VL_TRACE_DECL_BUS(tracep,c+30,0,"GROUP_SIZE",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::PARAMETER, VerilatedTraceSigType::LOGIC, 31,0);
    VL_TRACE_DECL_BUS(tracep,c+9,0,"g",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, 7,0);
    VL_TRACE_DECL_BUS(tracep,c+10,0,"p",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, 7,0);
    VL_TRACE_DECL_BIT(tracep,c+2,0,"cin",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC);
    VL_TRACE_DECL_BUS(tracep,c+26,0,"carry",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, 8,0);
    VL_TRACE_DECL_BIT(tracep,c+11,0,"G",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC);
    VL_TRACE_DECL_BIT(tracep,c+12,0,"P",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC);
    VL_TRACE_DECL_BUS(tracep,c+32,0,"NUM_GROUPS",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::PARAMETER, VerilatedTraceSigType::LOGIC, 31,0);
    VL_TRACE_PUSH_PREFIX(tracep, "gen_tree", VerilatedTracePrefixType::SCOPE_MODULE, 0, 0);
    VL_TRACE_DECL_BUS(tracep,c+13,0,"group_G",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, 1,0);
    VL_TRACE_DECL_BUS(tracep,c+14,0,"group_P",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, 1,0);
    VL_TRACE_DECL_BUS(tracep,c+27,0,"group_carry",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, 2,0);
    VL_TRACE_PUSH_PREFIX(tracep, "gen_group[0]", VerilatedTracePrefixType::SCOPE_MODULE, 0, 0);
    VL_TRACE_DECL_BUS(tracep,c+33,0,"LSB",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::PARAMETER, VerilatedTraceSigType::LOGIC, 31,0);
    VL_TRACE_DECL_BUS(tracep,c+30,0,"THIS_WIDTH",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::PARAMETER, VerilatedTraceSigType::LOGIC, 31,0);
    VL_TRACE_DECL_BUS(tracep,c+28,0,"local_carry",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, 4,0);
    VL_TRACE_PUSH_PREFIX(tracep, "u_group", VerilatedTracePrefixType::SCOPE_MODULE, 0, 0);
    VL_TRACE_DECL_BUS(tracep,c+30,0,"GROUP_SIZE",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::PARAMETER, VerilatedTraceSigType::LOGIC, 31,0);
    VL_TRACE_DECL_BUS(tracep,c+15,0,"p_in",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, 3,0);
    VL_TRACE_DECL_BUS(tracep,c+16,0,"g_in",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, 3,0);
    VL_TRACE_DECL_BIT(tracep,c+2,0,"cin",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC);
    VL_TRACE_DECL_BUS(tracep,c+28,0,"carries",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, 4,0);
    VL_TRACE_DECL_BIT(tracep,c+17,0,"P",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC);
    VL_TRACE_DECL_BIT(tracep,c+18,0,"G",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC);
    VL_TRACE_DECL_BUS(tracep,c+34,0,"i",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::INTEGER, 31,0);
    VL_TRACE_DECL_BUS(tracep,c+35,0,"j",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::INTEGER, 31,0);
    VL_TRACE_DECL_BIT(tracep,c+18,0,"acc",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC);
    VL_TRACE_DECL_BIT(tracep,c+17,0,"prefix",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC);
    VL_TRACE_POP_PREFIX(tracep);
    VL_TRACE_POP_PREFIX(tracep);
    VL_TRACE_PUSH_PREFIX(tracep, "gen_group[1]", VerilatedTracePrefixType::SCOPE_MODULE, 0, 0);
    VL_TRACE_DECL_BUS(tracep,c+30,0,"LSB",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::PARAMETER, VerilatedTraceSigType::LOGIC, 31,0);
    VL_TRACE_DECL_BUS(tracep,c+30,0,"THIS_WIDTH",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::PARAMETER, VerilatedTraceSigType::LOGIC, 31,0);
    VL_TRACE_DECL_BUS(tracep,c+19,0,"local_carry",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, 4,0);
    VL_TRACE_PUSH_PREFIX(tracep, "u_group", VerilatedTracePrefixType::SCOPE_MODULE, 0, 0);
    VL_TRACE_DECL_BUS(tracep,c+30,0,"GROUP_SIZE",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::PARAMETER, VerilatedTraceSigType::LOGIC, 31,0);
    VL_TRACE_DECL_BUS(tracep,c+20,0,"p_in",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, 3,0);
    VL_TRACE_DECL_BUS(tracep,c+21,0,"g_in",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, 3,0);
    VL_TRACE_DECL_BIT(tracep,c+22,0,"cin",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC);
    VL_TRACE_DECL_BUS(tracep,c+19,0,"carries",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, 4,0);
    VL_TRACE_DECL_BIT(tracep,c+23,0,"P",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC);
    VL_TRACE_DECL_BIT(tracep,c+24,0,"G",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC);
    VL_TRACE_DECL_BUS(tracep,c+34,0,"i",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::INTEGER, 31,0);
    VL_TRACE_DECL_BUS(tracep,c+35,0,"j",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::INTEGER, 31,0);
    VL_TRACE_DECL_BIT(tracep,c+24,0,"acc",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC);
    VL_TRACE_DECL_BIT(tracep,c+23,0,"prefix",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC);
    VL_TRACE_POP_PREFIX(tracep);
    VL_TRACE_POP_PREFIX(tracep);
    VL_TRACE_PUSH_PREFIX(tracep, "u_group_tree", VerilatedTracePrefixType::SCOPE_MODULE, 0, 0);
    VL_TRACE_DECL_BUS(tracep,c+32,0,"BIT_WIDTH",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::PARAMETER, VerilatedTraceSigType::LOGIC, 31,0);
    VL_TRACE_DECL_BUS(tracep,c+30,0,"GROUP_SIZE",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::PARAMETER, VerilatedTraceSigType::LOGIC, 31,0);
    VL_TRACE_DECL_BUS(tracep,c+13,0,"g",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, 1,0);
    VL_TRACE_DECL_BUS(tracep,c+14,0,"p",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, 1,0);
    VL_TRACE_DECL_BIT(tracep,c+2,0,"cin",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC);
    VL_TRACE_DECL_BUS(tracep,c+27,0,"carry",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, 2,0);
    VL_TRACE_DECL_BIT(tracep,c+11,0,"G",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC);
    VL_TRACE_DECL_BIT(tracep,c+12,0,"P",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC);
    VL_TRACE_DECL_BUS(tracep,c+36,0,"NUM_GROUPS",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::PARAMETER, VerilatedTraceSigType::LOGIC, 31,0);
    VL_TRACE_PUSH_PREFIX(tracep, "gen_leaf", VerilatedTracePrefixType::SCOPE_MODULE, 0, 0);
    VL_TRACE_PUSH_PREFIX(tracep, "u_leaf", VerilatedTracePrefixType::SCOPE_MODULE, 0, 0);
    VL_TRACE_DECL_BUS(tracep,c+32,0,"GROUP_SIZE",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::PARAMETER, VerilatedTraceSigType::LOGIC, 31,0);
    VL_TRACE_DECL_BUS(tracep,c+14,0,"p_in",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, 1,0);
    VL_TRACE_DECL_BUS(tracep,c+13,0,"g_in",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, 1,0);
    VL_TRACE_DECL_BIT(tracep,c+2,0,"cin",-1, VerilatedTraceSigDirection::INPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC);
    VL_TRACE_DECL_BUS(tracep,c+27,0,"carries",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC, 2,0);
    VL_TRACE_DECL_BIT(tracep,c+12,0,"P",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC);
    VL_TRACE_DECL_BIT(tracep,c+11,0,"G",-1, VerilatedTraceSigDirection::OUTPUT, VerilatedTraceSigKind::WIRE, VerilatedTraceSigType::LOGIC);
    VL_TRACE_DECL_BUS(tracep,c+37,0,"i",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::INTEGER, 31,0);
    VL_TRACE_DECL_BUS(tracep,c+35,0,"j",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::INTEGER, 31,0);
    VL_TRACE_DECL_BIT(tracep,c+11,0,"acc",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC);
    VL_TRACE_DECL_BIT(tracep,c+12,0,"prefix",-1, VerilatedTraceSigDirection::NONE, VerilatedTraceSigKind::VAR, VerilatedTraceSigType::LOGIC);
    VL_TRACE_POP_PREFIX(tracep);
    VL_TRACE_POP_PREFIX(tracep);
    VL_TRACE_POP_PREFIX(tracep);
    VL_TRACE_POP_PREFIX(tracep);
    VL_TRACE_POP_PREFIX(tracep);
    VL_TRACE_POP_PREFIX(tracep);
    VL_TRACE_POP_PREFIX(tracep);
}

VL_ATTR_COLD void Vtb_cla___024root__trace_init_top(Vtb_cla___024root* vlSelf, VerilatedFst* tracep) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_cla___024root__trace_init_top\n"); );
    Vtb_cla__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    Vtb_cla___024root__trace_init_sub__TOP__0(vlSelf, tracep);
}

VL_ATTR_COLD void Vtb_cla___024root__trace_const_0(void* voidSelf, VerilatedFst::Buffer* bufp);
VL_ATTR_COLD void Vtb_cla___024root__trace_full_0(void* voidSelf, VerilatedFst::Buffer* bufp);
void Vtb_cla___024root__trace_chg_0(void* voidSelf, VerilatedFst::Buffer* bufp);
void Vtb_cla___024root__trace_cleanup(void* voidSelf, VerilatedFst* /*unused*/);

VL_ATTR_COLD void Vtb_cla___024root__trace_register(Vtb_cla___024root* vlSelf, VerilatedFst* tracep) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_cla___024root__trace_register\n"); );
    Vtb_cla__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    tracep->addConstCb(&Vtb_cla___024root__trace_const_0, 0, vlSelf);
    tracep->addFullCb(&Vtb_cla___024root__trace_full_0, 0, vlSelf);
    tracep->addChgCb(&Vtb_cla___024root__trace_chg_0, 0, vlSelf);
    tracep->addCleanupCb(&Vtb_cla___024root__trace_cleanup, vlSelf);
}

VL_ATTR_COLD void Vtb_cla___024root__trace_const_0_sub_0(Vtb_cla___024root* vlSelf, VerilatedFst::Buffer* bufp);

VL_ATTR_COLD void Vtb_cla___024root__trace_const_0(void* voidSelf, VerilatedFst::Buffer* bufp) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_cla___024root__trace_const_0\n"); );
    // Body
    Vtb_cla___024root* const __restrict vlSelf VL_ATTR_UNUSED = static_cast<Vtb_cla___024root*>(voidSelf);
    Vtb_cla__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    Vtb_cla___024root__trace_const_0_sub_0((&vlSymsp->TOP), bufp);
}

VL_ATTR_COLD void Vtb_cla___024root__trace_const_0_sub_0(Vtb_cla___024root* vlSelf, VerilatedFst::Buffer* bufp) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_cla___024root__trace_const_0_sub_0\n"); );
    Vtb_cla__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    uint32_t* const oldp VL_ATTR_UNUSED = bufp->oldp(vlSymsp->__Vm_baseCode);
    bufp->fullIData(oldp+29,(8U),32);
    bufp->fullIData(oldp+30,(4U),32);
    bufp->fullIData(oldp+31,(0x00000100U),32);
    bufp->fullIData(oldp+32,(2U),32);
    bufp->fullIData(oldp+33,(0U),32);
    bufp->fullIData(oldp+34,(4U),32);
    bufp->fullIData(oldp+35,(0xffffffffU),32);
    bufp->fullIData(oldp+36,(1U),32);
    bufp->fullIData(oldp+37,(2U),32);
}

VL_ATTR_COLD void Vtb_cla___024root__trace_full_0_sub_0(Vtb_cla___024root* vlSelf, VerilatedFst::Buffer* bufp);

VL_ATTR_COLD void Vtb_cla___024root__trace_full_0(void* voidSelf, VerilatedFst::Buffer* bufp) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_cla___024root__trace_full_0\n"); );
    // Body
    Vtb_cla___024root* const __restrict vlSelf VL_ATTR_UNUSED = static_cast<Vtb_cla___024root*>(voidSelf);
    Vtb_cla__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    Vtb_cla___024root__trace_full_0_sub_0((&vlSymsp->TOP), bufp);
}

VL_ATTR_COLD void Vtb_cla___024root__trace_full_0_sub_0(Vtb_cla___024root* vlSelf, VerilatedFst::Buffer* bufp) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_cla___024root__trace_full_0_sub_0\n"); );
    Vtb_cla__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    uint32_t* const oldp VL_ATTR_UNUSED = bufp->oldp(vlSymsp->__Vm_baseCode);
    bufp->fullCData(oldp+0,(vlSelfRef.tb_cla__DOT__a),8);
    bufp->fullCData(oldp+1,(vlSelfRef.tb_cla__DOT__b),8);
    bufp->fullBit(oldp+2,(vlSelfRef.tb_cla__DOT__cin));
    bufp->fullSData(oldp+3,(vlSelfRef.tb_cla__DOT__expected),9);
    bufp->fullIData(oldp+4,(vlSelfRef.tb_cla__DOT__ai),32);
    bufp->fullIData(oldp+5,(vlSelfRef.tb_cla__DOT__bi),32);
    bufp->fullIData(oldp+6,(vlSelfRef.tb_cla__DOT__ci),32);
    bufp->fullIData(oldp+7,(vlSelfRef.tb_cla__DOT__errors),32);
    bufp->fullBit(oldp+8,((((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__gen_tree__DOT__gen_group__BRA__1__KET____DOT__u_group__DOT__cin) 
                            & (0xf0U == (0xf0U & (IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__p)))) 
                           | (IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__gen_tree__DOT__gen_group__BRA__1__KET____DOT__u_group__DOT__G))));
    bufp->fullCData(oldp+9,(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__g),8);
    bufp->fullCData(oldp+10,(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__p),8);
    bufp->fullBit(oldp+11,((((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__gen_tree__DOT__gen_group__BRA__0__KET____DOT__u_group__DOT__G) 
                             & (0xf0U == (0xf0U & (IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__p)))) 
                            | (IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__gen_tree__DOT__gen_group__BRA__1__KET____DOT__u_group__DOT__G))));
    bufp->fullBit(oldp+12,((0x000000ffU == (IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__p))));
    bufp->fullCData(oldp+13,((((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__gen_tree__DOT__gen_group__BRA__1__KET____DOT__u_group__DOT__G) 
                               << 1U) | (IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__gen_tree__DOT__gen_group__BRA__0__KET____DOT__u_group__DOT__G))),2);
    bufp->fullCData(oldp+14,((((0x0000000fU == (0x0000000fU 
                                                & ((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__p) 
                                                   >> 4U))) 
                               << 1U) | (0x0000000fU 
                                         == (0x0000000fU 
                                             & (IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__p))))),2);
    bufp->fullCData(oldp+15,((0x0000000fU & (IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__p))),4);
    bufp->fullCData(oldp+16,((0x0000000fU & (IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__g))),4);
    bufp->fullBit(oldp+17,((0x0000000fU == (0x0000000fU 
                                            & (IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__p)))));
    bufp->fullBit(oldp+18,(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__gen_tree__DOT__gen_group__BRA__0__KET____DOT__u_group__DOT__G));
    bufp->fullCData(oldp+19,(((((((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__gen_tree__DOT__gen_group__BRA__1__KET____DOT__u_group__DOT__cin) 
                                  & (0xf0U == (0xf0U 
                                               & (IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__p)))) 
                                 | (IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__gen_tree__DOT__gen_group__BRA__1__KET____DOT__u_group__DOT__G)) 
                                << 4U) | (((2U & (((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__g) 
                                                   >> 5U) 
                                                  | (((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__p) 
                                                      >> 5U) 
                                                     & ((IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_0) 
                                                        << 1U)))) 
                                           | (IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_0)) 
                                          << 2U)) | 
                              (((IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_3) 
                                << 1U) | (IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__gen_tree__DOT__gen_group__BRA__1__KET____DOT__u_group__DOT__cin)))),5);
    bufp->fullCData(oldp+20,((0x0000000fU & ((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__p) 
                                             >> 4U))),4);
    bufp->fullCData(oldp+21,((0x0000000fU & ((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__g) 
                                             >> 4U))),4);
    bufp->fullBit(oldp+22,(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__gen_tree__DOT__gen_group__BRA__1__KET____DOT__u_group__DOT__cin));
    bufp->fullBit(oldp+23,((0x0000000fU == (0x0000000fU 
                                            & ((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__p) 
                                               >> 4U)))));
    bufp->fullBit(oldp+24,(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__gen_tree__DOT__gen_group__BRA__1__KET____DOT__u_group__DOT__G));
    bufp->fullCData(oldp+25,(((((((2U & (((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__g) 
                                          >> 5U) | 
                                         (((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__p) 
                                           >> 5U) & 
                                          ((IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_0) 
                                           << 1U)))) 
                                  | (IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_0)) 
                                 << 6U) | (((IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_3) 
                                            << 5U) 
                                           | ((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__gen_tree__DOT__gen_group__BRA__1__KET____DOT__u_group__DOT__cin) 
                                              << 4U))) 
                               | ((((2U & (((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__g) 
                                            >> 1U) 
                                           | (((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__p) 
                                               >> 1U) 
                                              & ((IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_1) 
                                                 << 1U)))) 
                                    | (IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_1)) 
                                   << 2U) | (((IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_2) 
                                              << 1U) 
                                             | (IData)(vlSelfRef.tb_cla__DOT__cin)))) 
                              ^ (IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__p))),8);
    bufp->fullSData(oldp+26,(((((((((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__gen_tree__DOT__gen_group__BRA__1__KET____DOT__u_group__DOT__cin) 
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
                                    << 1U) | (IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__gen_tree__DOT__gen_group__BRA__1__KET____DOT__u_group__DOT__cin))) 
                               << 4U) | ((((2U & (((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__g) 
                                                   >> 1U) 
                                                  | (((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__p) 
                                                      >> 1U) 
                                                     & ((IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_1) 
                                                        << 1U)))) 
                                           | (IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_1)) 
                                          << 2U) | 
                                         (((IData)(vlSelfRef.__VdfgRegularize_h6e95ff9d_0_2) 
                                           << 1U) | (IData)(vlSelfRef.tb_cla__DOT__cin))))),9);
    bufp->fullCData(oldp+27,((((((IData)(vlSelfRef.tb_cla__DOT__cin) 
                                 & (0x000000ffU == (IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__p))) 
                                | (((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__gen_tree__DOT__gen_group__BRA__0__KET____DOT__u_group__DOT__G) 
                                    & (0xf0U == (0xf0U 
                                                 & (IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__p)))) 
                                   | (IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__gen_tree__DOT__gen_group__BRA__1__KET____DOT__u_group__DOT__G))) 
                               << 2U) | (((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__gen_tree__DOT__gen_group__BRA__1__KET____DOT__u_group__DOT__cin) 
                                          << 1U) | (IData)(vlSelfRef.tb_cla__DOT__cin)))),3);
    bufp->fullCData(oldp+28,(((((IData)(vlSelfRef.tb_cla__DOT__dut__DOT__tree__DOT__gen_tree__DOT__gen_group__BRA__1__KET____DOT__u_group__DOT__cin) 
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
