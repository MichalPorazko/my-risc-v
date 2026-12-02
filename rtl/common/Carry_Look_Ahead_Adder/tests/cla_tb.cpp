#include <cstdint>
#include <iostream>
#include <memory>
#include "VCLA.h"
#include "verilated.h"

int main(int argc, char** argv) {
    Verilated::commandArgs(argc, argv);
    auto dut = std::make_unique<VCLA>();
    constexpr unsigned width = 16;
    constexpr unsigned limit = 1u << width;
    unsigned errors = 0;

    for (unsigned a = 0; a < limit; ++a) {
        for (unsigned b = 0; b < limit; ++b) {
            for (unsigned cin = 0; cin < 2; ++cin) {
                dut->a = a;
                dut->b = b;
                dut->cin = cin;
                dut->eval();
                const unsigned expected = a + b + cin;
                const unsigned actual = (static_cast<unsigned>(dut->carry) << width)
                                      | static_cast<unsigned>(dut->sum);
                if (actual != expected) {
                    if (errors < 10) {
                        std::cerr << "CLA mismatch a=" << a << " b=" << b
                                  << " cin=" << cin << " got=" << actual
                                  << " expected=" << expected << '\n';
                    }
                    ++errors;
                }
            }
        }
    }

    dut->final();
    if (errors != 0) {
        std::cerr << "CLA Verilator test failed with " << errors << " errors\n";
        return 1;
    }
    std::cout << "CLA Verilator test passed\n";
    return 0;
}
