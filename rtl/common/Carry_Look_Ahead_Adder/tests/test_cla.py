import cocotb
from cocotb.triggers import Timer


@cocotb.test()
async def exhaustive_cla(dut):
    width = len(dut.a)
    limit = 1 << width

    for a in range(limit):
        for b in range(limit):
            for cin in (0, 1):
                dut.a.value = a
                dut.b.value = b
                dut.cin.value = cin
                await Timer(1, unit="ns")

                expected = a + b + cin
                actual = (int(dut.carry.value) << width) | int(dut.sum.value)
                assert actual == expected, (
                    f"a={a:#x} b={b:#x} cin={cin} "
                    f"actual={actual:#x} expected={expected:#x}"
                )
