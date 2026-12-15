
import cocotb
from cocotb.triggers import FallingEdge, RisingEdge, ReadOnly, NextTimeStep, Timer
import random
import os
import subprocess
import re
#       Test_Vec = (type, wdata, addr_base, addr_off, sign_extend)

def is_cross_boundary(Test_Vec):
    type = Test_Vec[0] 
    address = (Test_Vec[2]+ Test_Vec[3])
    addr_offset= address& 0x3
    crossing_hw = (type == 0x1) and (addr_offset==3)
    crossing_w = (type == 0x2) and (addr_offset!=0)
    if ( crossing_hw or crossing_w ):
            return True
    else:
        return False

async def check_dmem_req(dut, Test_Vec, we):
    address = (Test_Vec[2]+ Test_Vec[3])
    expected_addr = (address//4)*4
    
    if (is_cross_boundary(Test_Vec)):
        for _ in range(2):
            while int(dut.dmem_req_o.value) != 1:
                await RisingEdge(dut.clk)
            
            await FallingEdge(dut.clk)
            dut_address = int(dut.dmem_req_addr_o.value)
            dut_we = int(dut.dmem_req_we_o.value)

            assert dut_address == expected_addr, f"Dmem address mismatch: Expected:{expected_addr}, Got:{dut_address}"
            assert dut_we == we, f"Dmem we mismatch: Expected: {we}, Got:{dut_we}"
            # wait for that transaction to be granted/rvalid rsp
            if(we):
                await RisingEdge(dut.dmem_gnt_i)
            else:
                await RisingEdge(dut.dmem_rvalid_i)
            await RisingEdge(dut.clk)
            
            expected_addr+=4
    else:
        while int(dut.dmem_req_o.value) != 1:
                await RisingEdge(dut.clk)
        
        await FallingEdge(dut.clk)
        dut_address = int(dut.dmem_req_addr_o.value)
        dut_we = int(dut.dmem_req_we_o.value)

        assert dut_address == expected_addr, f"Dmem address mismatch: Expected:{expected_addr}, Got:{dut_address}"
        assert dut_we == we, f"Dmem we mismatch: Expected: {we}, Got:{dut_we}"

    
    

async def check_wb_val(dut, dmem_model, Test_Vec):
    type, _, addr_base, addr_off, sign_extend = Test_Vec
    address = (addr_base+ addr_off)
    aligned_address = (address//4)*4
    expected_wb = 0 
    read_val_vec = (aligned_address, 0, 0xF, 0)
    data0 = dmem_model.read_addr(read_val_vec)
    read_val_vec = (aligned_address+4, 0, 0xF, 0)
    data1 = dmem_model.read_addr(read_val_vec)
    byte_offset = address % 4

    if (is_cross_boundary(Test_Vec)):
        # Calculate offsets and extract relevant data
        if type == 1:  # Halfword
            if byte_offset == 3:
                extracted_data = ((data0 >> (8 * 3)) & 0xFF) | ((data1 & 0xFF) << 8)
            else:
                extracted_data = (data0 >> (8 * byte_offset)) & 0xFFFF
        elif type == 2:  # Word
            extracted_data = ((data0 >> (8 * byte_offset)) & 0xFFFFFFFF) | ((data1 & 0xFFFFFFFF) << (32 - 8 * byte_offset))

        # Apply sign or zero extension
        if sign_extend:
            sign_bit = 1 << (15 if type == 1 else 31)  # MSB for halfword or word
            if extracted_data & sign_bit:
                expected_wb = extracted_data | (~((1 << (16 if type == 1 else 32)) - 1))
            else:
                expected_wb = extracted_data
        else:
            expected_wb = extracted_data
        
        expected_wb = expected_wb & 0xFFFFFFFF
 
    else: # Aligned case
        if type == 0:  # Byte
            extracted_data = (data0 >> (8 * byte_offset)) & 0xFF
        elif type == 1:  # Halfword
            extracted_data = (data0 >> (8 * byte_offset)) & 0xFFFF
        elif type == 2:  # Word
            extracted_data = data0

        # Apply sign or zero extension
        if sign_extend:
            sign_bit = 1 << (7 if type == 0 else 15 if type == 1 else 31) # 0b10000000 , 0b1000000000000000
            if extracted_data & sign_bit:
                expected_wb = extracted_data | (~((1 << (8 if type == 0 else 16 if type == 1 else 32)) - 1))
            else:
                expected_wb = extracted_data
        else:
            expected_wb = extracted_data
        
        expected_wb = expected_wb & 0xFFFFFFFF
        expected_wb = expected_wb & 0xFFFFFFFF

    while int(dut.wb_if_rvalid_o.value) != 1:
            await RisingEdge(dut.clk)
        
    
    wb_if_rdata_o = int(dut.wb_if_rdata_o.value)

    assert wb_if_rdata_o == expected_wb, f"WB MISMATCH: Expected:{hex(expected_wb)}, Got:{hex(wb_if_rdata_o)}"
    


async def dut_init(dut):
    # iterate all the input signals and initialize with 0
    for signal in dut:
        try:
            signal.value = 0
        except Exception:
            pass

async def reset_dut(reset, duration_ns = 10):
    # Restart Interface
    reset.value = 1
    await Timer(duration_ns, unit="ns")
    reset.value = 0
    await Timer(duration_ns, unit="ns")
    reset.value = 1
    await Timer(duration_ns, unit='ns')
    reset._log.debug("Reset complete")



class DataMemory:
    def __init__(self):
        self.mem_array = [0] * (2**8)  # 32-bit memory addresses

    # Value tuple is a tuple (addr, we, be, wdata)
    def write_addr(self, value):
        """
        Perform a memory write operation considering the byte enable (BE).
        """
        addr, we, be, wdata = value

        if we:  # Write enable is asserted
            current_word = self.mem_array[addr]
            for byte_index in range(4):
                if be & (1 << byte_index):  
                    current_word &= ~(0xFF << (byte_index * 8))
                    current_word |= (wdata & (0xFF << (byte_index * 8)))

            self.mem_array[addr] = current_word

    def read_addr(self, value):
        """
        Perform a memory read operation considering the byte enable (BE).
        """
        addr, _, be, _ = value

        
        current_word = self.mem_array[addr]

        
        read_data = 0
        for byte_index in range(4):
            if be & (1 << byte_index):  
                read_data |= (current_word & (0xFF << (byte_index * 8)))

        return read_data

class ExReqDriver:
    def __init__(self, dut, name, clk, sb_callback):
        """
        Initialize the InputDriver.
        :param dut: The DUT instance.
        :param name: The name of the bus signals (e.g., 'input_bus').
        :param clk: Clock signal for synchronization.
        :param sb_callback: Callback function to handle data/address events.
        """
        self.dut = dut
        self.clk = clk
        self.callback = sb_callback
        
        # Initialize bus signals
        self.bus = {
            "req_i"         : getattr(dut, f"{name}_req_i"),
            "we_i"          : getattr(dut, f"{name}_we_i"),
            "type_i"        : getattr(dut, f"{name}_type_i"),
            "wdata_i"       : getattr(dut, f"{name}_wdata_i"),
            "addr_base_i"   : getattr(dut, f"{name}_addr_base_i"),
            "extend_mode_i" : getattr(dut, f"{name}_extend_mode_i"),              
            "addr_offset_i" : getattr(dut, f"{name}_addr_offset_i"),
            "ready_o"       : getattr(dut, f"{name}_ready_o"), 
        }

        # Reset bus values
        self.bus["req_i"].value = 0

    async def write_req(self, value):
        """
        Send a value over the bus.
        :param value: A tuple (type, wdata, base_addr, off_addr) to send on the bus.
        """
        # Random delay before request
        for _ in range(random.randint(1, 20)):
            await RisingEdge(self.clk)

        # Wait until ready signal is asserted
        # PROMPT: " ex_if_req_i Should only be asserted if the module is ready"
        while self.bus["ready_o"].value != 1:
            await RisingEdge(self.clk)

        # Drive the bus
        # PROMPT:
        # The module will register the calculated 
        # address, write data (if applicable), and control signals (e.g., write enable, byte enable) to signal a data memory request.
        self.bus["req_i"].value = 1
        self.bus["we_i"].value = 1
        self.bus["type_i"].value = value[0]
        self.bus["wdata_i"].value = value[1]
        self.bus["addr_base_i"].value = value[2]
        self.bus["addr_offset_i"].value = value[3]
        self.bus["extend_mode_i"].value = 0 # Doesn't affect write


        # Allow ReadOnly phase and trigger the callback
        await ReadOnly()
        self.callback(self.dut, int(self.bus["type_i"].value), int(self.bus["wdata_i"].value), int(self.bus["addr_base_i"].value), int(self.bus["addr_offset_i"].value))

        # Hold the enable signal for one clock cycle
        await RisingEdge(self.clk)
        self.bus["req_i"].value = 0
        self.bus["we_i"].value = 0

        
            

    async def read_req(self, value):
        """
        Send a value over the bus.
        :param value: A tuple (type, wdata, base_addr, off_addr) to send on the bus.
        """
        # Random delay before sending data
        #PROMPT: " ex_if_req_i Should only be asserted if the module is ready"
        for _ in range(random.randint(1, 20)):
            await RisingEdge(self.clk)

        # Wait until ready signal is asserted
        # PROMPT: " ex_if_req_i Should only be asserted if the module is ready"
        while self.bus["ready_o"].value != 1:
            await RisingEdge(self.clk)

        # Drive the bus
        # PROMPT:
        # The module will register the calculated 
        # address, write data (if applicable), and control signals (e.g., write enable, byte enable) to signal a data memory request.
        self.bus["req_i"].value = 1
        self.bus["we_i"].value = 0
        self.bus["type_i"].value = value[0]
        self.bus["wdata_i"].value = 0
        self.bus["addr_base_i"].value = value[2]
        self.bus["addr_offset_i"].value = value[3]
        self.bus["extend_mode_i"].value = value[4]
        self.extend = value[4]


        # Allow ReadOnly phase and trigger the callback
        await ReadOnly()
        self.callback(self.dut, int(self.bus["type_i"].value), int(self.bus["wdata_i"].value), int(self.bus["addr_base_i"].value), int(self.bus["addr_offset_i"].value))

        # Hold the enable signal for one clock cycle
        await RisingEdge(self.clk)
        self.bus["req_i"].value = 0

        


class dmemIFDriver:
    def __init__(self, dut, name, clk, dmem_model):
        """
        Initialize the InputDriver.
        :param dut: The DUT instance.
        :param name: The name of the bus signals (e.g., 'input_bus').
        :param clk: Clock signal for synchronization.
        """
        self.dut = dut
        self.clk = clk
        # Initialize bus signals
        self.bus = {
            "req_o"        : getattr(dut, f"{name}_req_o"),
            "req_addr_o"   : getattr(dut, f"{name}_req_addr_o"),
            "req_we_o"     : getattr(dut, f"{name}_req_we_o"),
            "req_be_o"     : getattr(dut, f"{name}_req_be_o"),
            "req_wdata_o"  : getattr(dut, f"{name}_req_wdata_o"),
            "rsp_rdata_i"  : getattr(dut, f"{name}_rsp_rdata_i"),
            "rvalid_i"     : getattr(dut, f"{name}_rvalid_i"),
            "gnt_i"        : getattr(dut, f"{name}_gnt_i"),    
        }

        # Reset bus values
        self.bus["rvalid_i"].value = 0
        self.bus["rsp_rdata_i"].value = 0
        self.bus["gnt_i"].value = 0
        self.dmem_model = dmem_model
        cocotb.start_soon(self._listening())


    async def _listening(self):
        while True:
            while self.bus["req_o"].value != 1:
                await RisingEdge(self.clk)
            addr = int(self.bus["req_addr_o"].value)
            we = int(self.bus["req_we_o"].value)
            be = int(self.bus["req_be_o"].value)
            wdata = int(self.bus["req_wdata_o"].value)
            Req_vector = (addr, we, be, wdata)
            await self._process_req(Req_vector)
            
          
    async def _process_req(self, value):
        """
        Send a value over the bus.
        :param value: A tuple (addr, we, be, wdata) to send on the bus.
        """
        # Wait random time to gnt the request 
        for _ in range(random.randint(1, 5)):
            await RisingEdge(self.clk)
        self.bus["gnt_i"].value = 1
        await RisingEdge(self.clk)
        self.bus["gnt_i"].value = 0
        await ReadOnly()
        if value[1] == 1: #Write req
            self.dmem_model.write_addr(value)
        else: #Read req
           # Read from mem model
           rdata = self.dmem_model.read_addr(value)
           for _ in range(random.randint(1, 5)):
               await RisingEdge(self.clk) 
           self.bus["rvalid_i"].value = 1
           self.bus["rsp_rdata_i"].value = rdata 
           await RisingEdge(self.clk)
           self.bus["rvalid_i"].value = 0
           self.bus["rsp_rdata_i"].value = 0
           
    
#################    ASSERTIONS STUFF        ###############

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
     
        
    