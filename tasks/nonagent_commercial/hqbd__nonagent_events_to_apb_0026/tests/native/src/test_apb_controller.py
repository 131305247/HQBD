import cocotb
from cocotb.triggers import RisingEdge, Timer
from cocotb.clock import Clock
import random
import harness_library as hrs_lb
from collections import deque

@cocotb.test()
async def test_apb_controller_with_delay(dut):
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    await hrs_lb.async_reset_dut(dut)

    dut.select_a_i.value = 0
    dut.select_b_i.value = 0
    dut.select_c_i.value = 0

    for _ in range(5):
        addr = random.randint(0x10000000, 0x1FFFFFFF)
        data = random.randint(0x00000000, 0xFFFFFFFF)
        dut.addr_a_i.value = addr
        dut.data_a_i.value = data
        await hrs_lb.run_apb_test_with_delay(dut, dut.select_a_i, addr, data)

@cocotb.test()
async def test_apb_controller_without_delay(dut):
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    await hrs_lb.async_reset_dut(dut)

    dut.select_a_i.value = 0
    dut.select_b_i.value = 0
    dut.select_c_i.value = 0

    for _ in range(5):
        addr = random.randint(0x10000000, 0x1FFFFFFF)
        data = random.randint(0x00000000, 0xFFFFFFFF)
        dut.addr_b_i.value = addr
        dut.data_b_i.value = data
        await hrs_lb.run_apb_test_without_delay(dut, dut.select_b_i, addr, data)

@cocotb.test()
async def test_apb_controller_with_timeout(dut):
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    await hrs_lb.async_reset_dut(dut)

    dut.select_a_i.value = 0
    dut.select_b_i.value = 0
    dut.select_c_i.value = 0

    addr = random.randint(0x10000000, 0x1FFFFFFF)
    data = random.randint(0x00000000, 0xFFFFFFFF)
    dut.addr_c_i.value = addr
    dut.data_c_i.value = data
    await hrs_lb.test_timeout(dut, dut.select_c_i, addr, data)


@cocotb.test()
async def test_apb_controller_varied_events(dut):
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    await hrs_lb.async_reset_dut(dut)

    # Scenario 1: All three select signals asserted simultaneously
    addr_a, data_a = hrs_lb.generate_random_event(0x1000_0000)
    addr_b, data_b = hrs_lb.generate_random_event(0x2000_0000)
    addr_c, data_c = hrs_lb.generate_random_event(0x3000_0000)

    dut.addr_a_i.value = addr_a
    dut.data_a_i.value = data_a
    dut.addr_b_i.value = addr_b
    dut.data_b_i.value = data_b
    dut.addr_c_i.value = addr_c
    dut.data_c_i.value = data_c

    dut.select_a_i.value = 1
    dut.select_b_i.value = 1
    dut.select_c_i.value = 1
    await RisingEdge(dut.clk)
    dut.select_a_i.value = 0
    dut.select_b_i.value = 0
    dut.select_c_i.value = 0

    await hrs_lb.check_apb_output_order_first_in_queue(dut, [
        {'select': dut.select_a_i, 'addr': addr_a, 'data': data_a}      
    ])

    await hrs_lb.check_apb_output_order_subsequent_2(dut, [
        {'select': dut.select_b_i,'addr': addr_b, 'data': data_b}, 
        {'select': dut.select_c_i,'addr': addr_c, 'data': data_c}   
    ])

    # Scenario 2: Two select signals (A and B)
    addr_a, data_a = hrs_lb.generate_random_event(0x1000_0000)
    addr_b, data_b = hrs_lb.generate_random_event(0x2000_0000)

    dut.addr_a_i.value = addr_a
    dut.data_a_i.value = data_a
    dut.addr_b_i.value = addr_b
    dut.data_b_i.value = data_b

    dut.select_a_i.value = 1
    dut.select_b_i.value = 1
    await RisingEdge(dut.clk)
    dut.select_a_i.value = 0
    dut.select_b_i.value = 0

    await hrs_lb.check_apb_output_order_first_in_queue(dut, [
        {'select': dut.select_a_i, 'addr': addr_a, 'data': data_a}      
    ])

    await hrs_lb.check_apb_output_order_subsequent_2(dut, [
        {'select': dut.select_b_i,'addr': addr_b, 'data': data_b}  
    ])

    # Scenario 3: Two select signals (B and C)
    addr_b, data_b = hrs_lb.generate_random_event(0x2000_0000)
    addr_c, data_c = hrs_lb.generate_random_event(0x3000_0000)

    dut.addr_b_i.value = addr_b
    dut.data_b_i.value = data_b
    dut.addr_c_i.value = addr_c
    dut.data_c_i.value = data_c

    dut.select_b_i.value = 1
    dut.select_c_i.value = 1
    await RisingEdge(dut.clk)
    dut.select_b_i.value = 0
    dut.select_c_i.value = 0

    await hrs_lb.check_apb_output_order_first_in_queue(dut, [
        {'select': dut.select_b_i, 'addr': addr_b, 'data': data_b}      
    ])

    await hrs_lb.check_apb_output_order_subsequent_2(dut, [
        {'select': dut.select_c_i,'addr': addr_c, 'data': data_c}  
    ])
 

    # Scenario 4: Overlapping Event Reassertion
    addr_a, data_a = hrs_lb.generate_random_event(0x1000_0000)
    addr_b, data_b = hrs_lb.generate_random_event(0x2000_0000)
    addr_c, data_c = hrs_lb.generate_random_event(0x3000_0000)

    dut.addr_a_i.value = addr_a
    dut.data_a_i.value = data_a
    dut.addr_b_i.value = addr_b
    dut.data_b_i.value = data_b
    dut.addr_c_i.value = addr_c
    dut.data_c_i.value = data_c

    dut.select_a_i.value = 1
    dut.select_b_i.value = 1
    dut.select_c_i.value = 1
    await RisingEdge(dut.clk)
    dut.select_a_i.value = 0
    dut.select_b_i.value = 0
    dut.select_c_i.value = 0

    await hrs_lb.check_apb_output_order_first_in_queue(dut, [
        {'select': dut.select_a_i, 'addr': addr_a, 'data': data_a}      
    ])

    dut.select_a_i.value = 1
    await RisingEdge(dut.clk)
    dut.select_a_i.value = 0

    await hrs_lb.check_apb_output_order_subsequent_1(dut, [
        {'select': dut.select_b_i,'addr': addr_b, 'data': data_b}
    ])

    dut.select_b_i.value = 1
    await RisingEdge(dut.clk)
    dut.select_b_i.value = 0    

    await hrs_lb.check_apb_output_order_subsequent_1(dut, [
        {'select': dut.select_c_i,'addr': addr_c, 'data': data_c}   
    ])

    dut.select_c_i.value = 1
    await RisingEdge(dut.clk)
    dut.select_c_i.value = 0    

    await hrs_lb.check_apb_output_order_subsequent_1(dut, [
        {'select': dut.select_a_i,'addr': addr_a, 'data': data_a} 
    ])

    await hrs_lb.check_apb_output_order_subsequent_2(dut, [
        {'select': dut.select_b_i,'addr': addr_b, 'data': data_b}, 
        {'select': dut.select_c_i,'addr': addr_c, 'data': data_c}   
    ])
  
     # Scenario 5: Overlapping Event Reassertion with an select signal already latched
    addr_a, data_a = hrs_lb.generate_random_event(0x1000_0000)
    addr_b, data_b = hrs_lb.generate_random_event(0x2000_0000)
    addr_c, data_c = hrs_lb.generate_random_event(0x3000_0000)

    dut.addr_a_i.value = addr_a
    dut.data_a_i.value = data_a
    dut.addr_b_i.value = addr_b
    dut.data_b_i.value = data_b
    dut.addr_c_i.value = addr_c
    dut.data_c_i.value = data_c

    dut.select_a_i.value = 1
    dut.select_b_i.value = 1
    dut.select_c_i.value = 1
    await RisingEdge(dut.clk)
    dut.select_a_i.value = 0
    dut.select_b_i.value = 0
    dut.select_c_i.value = 0

    await hrs_lb.check_apb_output_order_first_in_queue(dut, [
        {'select': dut.select_a_i, 'addr': addr_a, 'data': data_a}      
    ])

    await RisingEdge(dut.clk)

    await hrs_lb.check_apb_output_order_subsequent_1(dut, [
        {'select': dut.select_b_i,'addr': addr_b, 'data': data_b}
    ])

    dut.select_b_i.value = 1
    await RisingEdge(dut.clk)
    dut.select_b_i.value = 0     

    await hrs_lb.check_apb_output_order_subsequent_1(dut, [
        {'select': dut.select_c_i,'addr': addr_c, 'data': data_c} 
    ])

    dut.select_a_i.value = 1
    await RisingEdge(dut.clk)
    dut.select_a_i.value = 0  

    await RisingEdge(dut.clk)

    await hrs_lb.check_apb_output_order_subsequent_1(dut, [
        {'select': dut.select_b_i,'addr': addr_b, 'data': data_b}
    ])
  