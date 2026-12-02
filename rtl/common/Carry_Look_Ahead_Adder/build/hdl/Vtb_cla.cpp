// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Model implementation (design independent parts)

#include "Vtb_cla__pch.h"
#include "verilated_fst_c.h"

//============================================================
// Constructors

Vtb_cla::Vtb_cla(VerilatedContext* _vcontextp__, const char* _vcname__)
    : VerilatedModel{*_vcontextp__}
    , vlSymsp{new Vtb_cla__Syms(contextp(), _vcname__, this)}
    , rootp{&(vlSymsp->TOP)}
{
    // Register model with the context
    contextp()->addModel(this);
    contextp()->traceBaseModelCbAdd(
        [this](VerilatedTraceBaseC* tfp, int levels, int options) { traceBaseModel(tfp, levels, options); });
}

Vtb_cla::Vtb_cla(const char* _vcname__)
    : Vtb_cla(Verilated::threadContextp(), _vcname__)
{
}

//============================================================
// Destructor

Vtb_cla::~Vtb_cla() {
    delete vlSymsp;
}

//============================================================
// Evaluation function

#ifdef VL_DEBUG
void Vtb_cla___024root___eval_debug_assertions(Vtb_cla___024root* vlSelf);
#endif  // VL_DEBUG
void Vtb_cla___024root___eval_static(Vtb_cla___024root* vlSelf);
void Vtb_cla___024root___eval_initial(Vtb_cla___024root* vlSelf);
void Vtb_cla___024root___eval_settle(Vtb_cla___024root* vlSelf);
void Vtb_cla___024root___eval(Vtb_cla___024root* vlSelf);

void Vtb_cla::eval_step() {
    VL_DEBUG_IF(VL_DBG_MSGF("+++++TOP Evaluate Vtb_cla::eval_step\n"); );
#ifdef VL_DEBUG
    // Debug assertions
    Vtb_cla___024root___eval_debug_assertions(&(vlSymsp->TOP));
#endif  // VL_DEBUG
    vlSymsp->__Vm_activity = true;
    vlSymsp->__Vm_deleter.deleteAll();
    if (VL_UNLIKELY(!vlSymsp->__Vm_didInit)) {
        VL_DEBUG_IF(VL_DBG_MSGF("+ Initial\n"););
        Vtb_cla___024root___eval_static(&(vlSymsp->TOP));
        Vtb_cla___024root___eval_initial(&(vlSymsp->TOP));
        Vtb_cla___024root___eval_settle(&(vlSymsp->TOP));
        vlSymsp->__Vm_didInit = true;
    }
    VL_DEBUG_IF(VL_DBG_MSGF("+ Eval\n"););
    Vtb_cla___024root___eval(&(vlSymsp->TOP));
    // Evaluate cleanup
    Verilated::endOfEval(vlSymsp->__Vm_evalMsgQp);
}

void Vtb_cla::eval_end_step() {
    VL_DEBUG_IF(VL_DBG_MSGF("+eval_end_step Vtb_cla::eval_end_step\n"); );
#ifdef VM_TRACE
    // Tracing
    if (VL_UNLIKELY(vlSymsp->__Vm_dumping)) vlSymsp->_traceDump();
#endif  // VM_TRACE
}

//============================================================
// Events and timing
bool Vtb_cla::eventsPending() { return !vlSymsp->TOP.__VdlySched.empty() && !contextp()->gotFinish(); }

uint64_t Vtb_cla::nextTimeSlot() { return vlSymsp->TOP.__VdlySched.nextTimeSlot(); }

//============================================================
// Utilities

const char* Vtb_cla::name() const {
    return vlSymsp->name();
}

//============================================================
// Invoke final blocks

void Vtb_cla___024root___eval_final(Vtb_cla___024root* vlSelf);

VL_ATTR_COLD void Vtb_cla::final() {
    contextp()->executingFinal(true);
    Vtb_cla___024root___eval_final(&(vlSymsp->TOP));
    contextp()->executingFinal(false);
}

//============================================================
// Implementations of abstract methods from VerilatedModel

const char* Vtb_cla::hierName() const { return vlSymsp->name(); }
const char* Vtb_cla::modelName() const { return "Vtb_cla"; }
unsigned Vtb_cla::threads() const { return 1; }
void Vtb_cla::prepareClone() const { contextp()->prepareClone(); }
void Vtb_cla::atClone() const {
    contextp()->threadPoolpOnClone();
}
std::unique_ptr<VerilatedTraceConfig> Vtb_cla::traceConfig() const {
    return std::unique_ptr<VerilatedTraceConfig>{new VerilatedTraceConfig{false, false, false}};
};

//============================================================
// Trace configuration

void Vtb_cla___024root__trace_decl_types(VerilatedFst* tracep);

void Vtb_cla___024root__trace_init_top(Vtb_cla___024root* vlSelf, VerilatedFst* tracep);

VL_ATTR_COLD static void trace_init(void* voidSelf, VerilatedFst* tracep, uint32_t code) {
    // Callback from tracep->open()
    Vtb_cla___024root* const __restrict vlSelf VL_ATTR_UNUSED = static_cast<Vtb_cla___024root*>(voidSelf);
    Vtb_cla__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    if (!vlSymsp->_vm_contextp__->calcUnusedSigs()) {
        VL_FATAL_MT(__FILE__, __LINE__, __FILE__,
            "Turning on wave traces requires Verilated::traceEverOn(true) call before time 0.");
    }
    vlSymsp->__Vm_baseCode = code;
    tracep->pushPrefix(vlSymsp->name(), VerilatedTracePrefixType::SCOPE_MODULE);
    Vtb_cla___024root__trace_decl_types(tracep);
    Vtb_cla___024root__trace_init_top(vlSelf, tracep);
    tracep->popPrefix();
}

VL_ATTR_COLD void Vtb_cla___024root__trace_register(Vtb_cla___024root* vlSelf, VerilatedFst* tracep);

VL_ATTR_COLD void Vtb_cla::traceBaseModel(VerilatedTraceBaseC* tfp, int levels, int options) {
    (void)levels; (void)options;
    VerilatedFstC* const stfp = dynamic_cast<VerilatedFstC*>(tfp);
    if (VL_UNLIKELY(!stfp)) {
        vl_fatal(__FILE__, __LINE__, __FILE__,"'Vtb_cla::trace()' called on non-VerilatedFstC object;"
            " use --trace-fst with VerilatedFst object, and --trace-vcd with VerilatedVcd object");
    }
    stfp->spTrace()->addModel(this);
    stfp->spTrace()->addInitCb(&trace_init, &(vlSymsp->TOP), name(), false, 38);
    Vtb_cla___024root__trace_register(&(vlSymsp->TOP), stfp->spTrace());
}
