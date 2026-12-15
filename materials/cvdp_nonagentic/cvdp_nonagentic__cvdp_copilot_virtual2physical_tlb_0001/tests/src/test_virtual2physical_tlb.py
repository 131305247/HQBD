import cocotb
# import uvm_pkg::*
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, RisingEdge, ClockCycles, Timer
# from cocotb.results import TestFailure
import random
import time
import harness_library as hrs_lb
import math
       
@cocotb.test()
async def test_virtual2physical_tlb(dut):
    # Parameters
    ADDR_WIDTH = 8
    PAGE_WIDTH = 8
    TLB_SIZE = 4
    PAGE_TABLE_SIZE = 16

    # Initialize clock
    clock = Clock(dut.clk, 10, unit="ns")
    cocotb.start_soon(clock.start())

    # Initialize signals
    dut.reset.value = 1
    dut.virtual_address.value = 0
    await Timer(20, unit="ns")
    dut.reset.value = 0
    await Timer(60, unit="ns")
    # Initialize page table memory
    page_table_memory = [i for i in range(PAGE_TABLE_SIZE)]

    # Test 1: Random Test for Virtual Address Translation
    for _ in range(10):
        await FallingEdge(dut.clk)
        dut.virtual_address.value = random.randint(0,7)  # Random virtual address
        await RisingEdge(dut.clk)
        await Timer(1, unit="ns")
        if int(dut.physical_address.value) != page_table_memory[int(dut.virtual_address.value)]:
            print(f"TEST 1 FAILED! Virtual Address: {int(dut.virtual_address.value)}, "
                          f"Expected: {page_table_memory[int(dut.virtual_address.value)]}, "
                          f"Got: {int(dut.physical_address.value)}")
        else:
            print(f"TEST 1 PASSED! Virtual Address: {int(dut.virtual_address.value)}, "
                         f"Physical Address: {int(dut.physical_address.value)}")
            
        assert int(dut.physical_address.value) == page_table_memory[int(dut.virtual_address.value)], f"TEST 1 PASSED! Virtual Address: {int(dut.virtual_address.value)},Physical Address: {int(dut.physical_address.value)}"
        

    # Miss Test (0 to 15)
    j = 7
    for _ in range(8):
        await FallingEdge(dut.clk)
        j = j + 1
        dut.virtual_address.value = j  # Virtual address outside valid range
        await RisingEdge(dut.clk)
        if int(dut.miss.value) != 1:
            print(f"MISS TEST FAILED! Virtual Address: {int(dut.virtual_address.value)}, "
                          f"Miss: {int(dut.miss.value)} (Expected: 1)")
        else:
            print(f"MISS TEST PASSED! Virtual Address: {int(dut.virtual_address.value)} "
                         f"resulted in a Miss")

    # Hit Cache Test (Initialize TLB and check hits)
    tlb_values = [i for i in range(TLB_SIZE)]
    for i in range(TLB_SIZE):
        await FallingEdge(dut.clk)
        dut.virtual_address.value = i
        await RisingEdge(dut.clk)
    
    # Test if hits occur for the initialized TLB values
    for i in range(TLB_SIZE):
        await FallingEdge(dut.clk)
        dut.virtual_address.value = tlb_values[i]
        await RisingEdge(dut.clk)
        assert int(dut.hit.value) == 1, f"HIT TEST FAILED! Virtual Address: {int(dut.virtual_address.value)},{int(dut.hit.value)} (Expected: 1)"
        if int(dut.hit.value) != 1:
            print(f"HIT TEST FAILED! Virtual Address: {int(dut.virtual_address.value)}, "
                          f"Hit: {int(dut.hit.value)} (Expected: 1)")
        else:
            print(f"HIT TEST PASSED! Virtual Address: {dut.virtual_address.value} "
                         f"resulted in a Hit")

    # Finish simulation
    await Timer(100, unit="ns")
    print("Simulation completed.")
