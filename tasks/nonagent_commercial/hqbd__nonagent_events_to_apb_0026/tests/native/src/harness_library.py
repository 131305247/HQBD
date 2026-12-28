
from cocotb.triggers import FallingEdge, RisingEdge, Timer
from cocotb_tools.runner import get_runner
import random
import struct
import os
import subprocess
import re

def xrun_tb(lang:str="sv"):
    VALID_RTYPE = ("sv" , "v")
    if lang not in VALID_RTYPE:
        raise ValueError("Invalid argument for xrun_tb function.")
    cmd = f"xrun -coverage all -covoverwrite /code/rtl/*.{lang} /code/verif/*.{lang} {'-sv' if lang == 'sv' else ''} -covtest test -svseed random -logfile simulation.log -work sim_build -vcd dumpon"
    # print(cmd)
    assert(subprocess.run(cmd, shell=True)), "Simulation didn't ran correctly."

def runner(module, toplevel, src:list, plusargs:list =[], args:tuple = (), parameter:dict={},
           wave:bool = False, sim:str = "icarus"):
    runner = get_runner(sim)
    runner.build(
        sources=src,
        hdl_toplevel=toplevel,
        # Arguments
        parameters=parameter,
        # compiler args
        build_args=args,
        always=True,
        clean=True,
        verbose=True,
        timescale=("1ns", "1ns"),
        log_file="build.log")
    runner.test(hdl_toplevel=toplevel, test_module=module, waves=wave, plusargs=plusargs, log_file="sim.log")

def coverage_report(asrt_type:str):
    '''asrt_type: assertion, toggle, overall'''
    cmd = f"imc -load /code/rundir/sim_build/cov_work/scope/test -execcmd \"report -metrics {asrt_type} -all -aspect sim -assertionStatus -overwrite -text -out coverage.log\""
    assert(subprocess.run(cmd, shell=True)), "Coverage merge didn't ran correctly."

def covt_report_check():

    metrics = {}

    with open("/code/rundir/coverage.log") as f:
        lines = f.readlines()

    # ----------------------------------------
    # - Evaluate Report
    # ----------------------------------------
    column = re.split(r'\s{2,}', lines[0].strip())
    for line in lines[2:]:
        info = re.split(r'\s{2,}', line.strip())
        inst = info[0].lstrip('|-')
        metrics [inst] = {column[i]: info[i].split('%')[0] for i in range(1, len(column))}

    print("Metrics:")
    print(metrics)

    if "Overall Average" in metrics[os.getenv("TOPLEVEL")]:
        assert float(metrics[os.getenv("TOPLEVEL")]["Overall Average"]) >= float(os.getenv("TARGET")), "Didn't achieved the required coverage result."
    elif "Assertion" in metrics[os.getenv("TOPLEVEL")]:
        assert float(metrics[os.getenv("TOPLEVEL")]["Assertion"]) >= 100.00, "Didn't achieved the required coverage result."
    elif "Toggle" in metrics[os.getenv("TOPLEVEL")]:
        assert float(metrics[os.getenv("TOPLEVEL")]["Toggle"]) >= float(os.getenv("TARGET")), "Didn't achieved the required coverage result."
    elif "Block" in metrics[os.getenv("TOPLEVEL")]:
        assert float(metrics[os.getenv("TOPLEVEL")]["Block"]) >= float(os.getenv("TARGET")), "Didn't achieved the required coverage result."
    else:
        assert False, "Couldn't find the required coverage result."

def save_vcd(wave:bool, toplevel:str, new_name:str):
    if wave:
        os.makedirs("vcd", exist_ok=True)
        os.rename(f'./sim_build/{toplevel}.fst', f'./vcd/{new_name}.fst')

async def reset(dut):
    await FallingEdge(dut.clock)
    dut.reset.value = 1

    await FallingEdge(dut.clock)
    dut.reset.value = 0
    print("[DEBUG] Reset complete")

async def dut_init(dut):
    # iterate all the input signals and initialize with 0
    for signal in dut:
        try:
            signal.value = 0
        except Exception:
            pass


def generate_random_event(base_addr):
    addr = random.randint(base_addr, base_addr + 0x0FFF_FFFF)
    data = random.randint(0x0000_0000, 0xFFFF_FFFF)
    return addr, data

async def async_reset_dut(dut):
    dut.reset_n.value = 1
    await FallingEdge(dut.clk)
    dut.reset_n.value = 0
    await Timer(2, unit="ns")  # Small delay
    assert dut.apb_psel_o.value == 0, "APB select should be 0 at reset"
    assert dut.apb_penable_o.value == 0, "APB enable should be 0 at reset"
    assert dut.apb_pwrite_o.value == 0, "APB write signal should be 0 at reset"
    assert dut.apb_paddr_o.value == 0, "APB address should be 0 at reset"
    assert dut.apb_pwdata_o.value == 0, "APB data should be 0 at reset"
    await RisingEdge(dut.clk)
    dut.reset_n.value = 1
    await RisingEdge(dut.clk)

async def run_apb_test_with_delay(dut, select_signal, expected_addr, expected_data):
    select_signal.value = 1
    dut.apb_pready_i.value = 0

    await RisingEdge(dut.clk)
    select_signal.value = 0

    latency_sel = 0
    while dut.apb_psel_o.value == 0:
        await RisingEdge(dut.clk)
        latency_sel += 1

    assert latency_sel == 3, f"Latency from `apb_psel_o` should be 3 cycles, got {latency_sel}"
    assert dut.apb_psel_o.value == 1, "APB select signal should be high in SETUP state"
    assert dut.apb_paddr_o.value == expected_addr, f"APB address mismatch: {hex(expected_addr)}"
    assert dut.apb_pwdata_o.value == expected_data, f"APB data mismatch: {hex(expected_data)}"

    latency_enable = 0
    while dut.apb_penable_o.value == 0:
        await RisingEdge(dut.clk)
        latency_enable += 1

    assert latency_enable == 1, f"Latency from `apb_psel_o` to `apb_penable_o` is wrong, got {latency_enable}"
    assert dut.apb_penable_o.value == 1, "APB enable signal should be asserted in ACCESS state"
    assert dut.apb_pwrite_o.value == 1, "APB write signal should be high in SETUP state"

    await Timer(3, unit="ns")
    dut.apb_pready_i.value = 1
    await RisingEdge(dut.clk)
    dut.apb_pready_i.value = 0

    latency_rdy = 0
    while dut.apb_penable_o.value == 1:
        await RisingEdge(dut.clk)
        latency_rdy += 1

    assert latency_rdy == 1, f"Latency from `apb_penable_o` deassertion is wrong, got {latency_rdy}"
    assert dut.apb_psel_o.value == 0, "APB select signal should be deasserted after ACCESS"
    assert dut.apb_penable_o.value == 0, "APB enable signal should be deasserted after ACCESS state"    
    assert dut.apb_pwrite_o.value == 0, "APB write signal should be deasserted after ACCESS state"  
    assert dut.apb_paddr_o.value == 0, "APB address should be deasserted after ACCESS state"
    assert dut.apb_pwdata_o.value == 0, "APB data should be deasserted after ACCESS state"        

async def run_apb_test_without_delay(dut, select_signal, expected_addr, expected_data):
    select_signal.value = 1
    dut.apb_pready_i.value = 0

    await RisingEdge(dut.clk)
    select_signal.value = 0

    latency_sel = 0  
    while dut.apb_psel_o.value == 0:
        await RisingEdge(dut.clk)
        latency_sel += 1

    dut.apb_pready_i.value = 1  
    assert latency_sel == 3, f"Latency from `apb_psel_o` should be 3 cycles, got {latency_sel}"
    assert dut.apb_psel_o.value == 1, "APB select signal should be high in SETUP state"
    assert dut.apb_paddr_o.value == expected_addr, f"APB address mismatch: {hex(expected_addr)}"
    assert dut.apb_pwdata_o.value == expected_data, f"APB data mismatch: {hex(expected_data)}"

    await RisingEdge(dut.clk)
    assert dut.apb_penable_o.value == 1, "APB enable signal should be asserted in ACCESS state"
    assert dut.apb_pwrite_o.value == 1, "APB write signal should be high in SETUP state"
    dut.apb_pready_i.value = 0  
    
    latency_rdy = 0
    while dut.apb_penable_o.value == 1:
        await RisingEdge(dut.clk)
        latency_rdy += 1

    assert latency_rdy == 1, f"Latency from `apb_penable_o` deassertion is wrong, got {latency_rdy}"
    assert dut.apb_psel_o.value == 0, "APB select signal should be deasserted after ACCESS"
    assert dut.apb_penable_o.value == 0, "APB enable signal should be deasserted after ACCESS state"    
    assert dut.apb_pwrite_o.value == 0, "APB write signal should be deasserted after ACCESS state" 
    assert dut.apb_paddr_o.value == 0, "APB address should be deasserted after ACCESS state"
    assert dut.apb_pwdata_o.value == 0, "APB data should be deasserted after ACCESS state"       

async def test_timeout(dut, select_signal, expected_addr, expected_data):
    select_signal.value = 1
    dut.apb_pready_i.value = 0

    await RisingEdge(dut.clk)
    select_signal.value = 0
    for _ in range(5): 
        await RisingEdge(dut.clk)

    timeout_cycles = 15
    for _ in range(timeout_cycles):
        await RisingEdge(dut.clk)

    assert dut.apb_psel_o.value == 0, "APB select should be deasserted after timeout"
    assert dut.apb_penable_o.value == 0, "APB enable should be deasserted after timeout"  
    assert dut.apb_pwrite_o.value == 0, "APB write signal should be deasserted after timeout" 
    assert dut.apb_paddr_o.value == 0, "APB address should be deasserted after timeout"
    assert dut.apb_pwdata_o.value == 0, "APB data should be deasserted after timeout"          

async def check_apb_output_order_first_in_queue(dut, events):
    for event in events:
        select_signal = event['select']
        addr = event['addr']
        data = event['data']
        
        for _ in range(3):
            await RisingEdge(dut.clk) 
        assert dut.apb_psel_o.value == 1, "APB select signal should be high"

        await RisingEdge(dut.clk)
        assert dut.apb_penable_o.value == 1, "APB enable should be high during transaction"
        assert int(dut.apb_paddr_o.value) == addr, f"APB address should match {hex(addr)}. Found: {hex(int(dut.apb_paddr_o.value))}"
        assert int(dut.apb_pwdata_o.value) == data, f"APB data should match {hex(data)}. Found: {hex(int(dut.apb_pwdata_o.value))}"

        for _ in range(3,8):
            await RisingEdge(dut.clk)
        dut.apb_pready_i.value = 1
        await RisingEdge(dut.clk)
        dut.apb_pready_i.value = 0
        
        await RisingEdge(dut.clk)
        assert dut.apb_psel_o.value == 0, "APB select should be deasserted after transaction"
        assert dut.apb_penable_o.value == 0, "APB enable should be deasserted after transaction"
        assert dut.apb_paddr_o.value == 0, "APB address should be deasserted after transaction"
        assert dut.apb_pwdata_o.value == 0, "APB data should be deasserted after transaction"


async def check_apb_output_order_subsequent_1(dut, events):
    for event in events:
        select_signal = event['select']
        addr = event['addr']
        data = event['data']
        
        
        assert dut.apb_psel_o.value == 1, "APB select signal should be high"

        await RisingEdge(dut.clk)
        assert dut.apb_penable_o.value == 1, "APB enable should be high during transaction"
        assert int(dut.apb_paddr_o.value) == addr, f"APB address should match {hex(addr)}. Found: {hex(int(dut.apb_paddr_o.value))}"
        assert int(dut.apb_pwdata_o.value) == data, f"APB data should match {hex(data)}. Found: {hex(int(dut.apb_pwdata_o.value))}"

        for _ in range(3,8):
            await RisingEdge(dut.clk)
        dut.apb_pready_i.value = 1
        await RisingEdge(dut.clk)
        dut.apb_pready_i.value = 0
        
        await RisingEdge(dut.clk)
        assert dut.apb_psel_o.value == 0, "APB select should be deasserted after transaction"
        assert dut.apb_penable_o.value == 0, "APB enable should be deasserted after transaction"
        assert dut.apb_paddr_o.value == 0, "APB address should be deasserted after transaction"
        assert dut.apb_pwdata_o.value == 0, "APB data should be deasserted after transaction"


async def check_apb_output_order_subsequent_2(dut, events):
    for event in events:
        select_signal = event['select']
        addr = event['addr']
        data = event['data']
        
        await RisingEdge(dut.clk)
        assert dut.apb_psel_o.value == 1, "APB select signal should be high"

        await RisingEdge(dut.clk)
        assert dut.apb_penable_o.value == 1, "APB enable should be high during transaction"
        assert int(dut.apb_paddr_o.value) == addr, f"APB address should match {hex(addr)}. Found: {hex(int(dut.apb_paddr_o.value))}"
        assert int(dut.apb_pwdata_o.value) == data, f"APB data should match {hex(data)}. Found: {hex(int(dut.apb_pwdata_o.value))}"

        for _ in range(3,8):
            await RisingEdge(dut.clk)
        dut.apb_pready_i.value = 1
        await RisingEdge(dut.clk)
        dut.apb_pready_i.value = 0
        
        await RisingEdge(dut.clk)
        assert dut.apb_psel_o.value == 0, "APB select should be deasserted after transaction"
        assert dut.apb_penable_o.value == 0, "APB enable should be deasserted after transaction"
        assert dut.apb_paddr_o.value == 0, "APB address should be deasserted after transaction"
        assert dut.apb_pwdata_o.value == 0, "APB data should be deasserted after transaction"

