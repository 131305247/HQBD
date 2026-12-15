import cocotb
from cocotb.triggers import FallingEdge, RisingEdge, Timer
import random

async def dut_init(dut):
    # iterate all the input signals and initialize with 0
    for signal in dut:
        try:
            signal.value = 0
        except Exception:
            pass

# Reset the DUT (design under test)
async def reset_dut(dut, reset_n, duration_ns=10):
    reset_n.value = 0
    await Timer(duration_ns, unit='ns')    
    #await RisingEdge(dut.clk)
    reset_n.value = 1
    await Timer(duration_ns, unit="ns")
    #await RisingEdge(dut.clk)
    reset_n.value = 0
    await Timer(duration_ns, unit='ns')
    #await RisingEdge(dut.clk)
    reset_n._log.debug("Reset complete")   

async def axi_lite_write(dut, addr, data):
    """Perform a single AXI-Lite write transaction."""
    dut.s_axil_ctrl_awaddr.value = addr
    dut.s_axil_ctrl_wdata.value = data
    dut.s_axil_ctrl_awvalid.value = 1
    dut.s_axil_ctrl_wvalid.value = 1
    dut.s_axil_ctrl_bready.value = 1
    ack = 0

    while ack == 0:    
        await RisingEdge(dut.clk)
        ack = 1 if (dut.s_axil_ctrl_awready.value and dut.s_axil_ctrl_wready.value) else 0
    await RisingEdge(dut.clk)

    dut.s_axil_ctrl_awvalid.value = 0
    dut.s_axil_ctrl_wvalid.value = 0
    await RisingEdge(dut.clk)

async def axi_lite_read(dut, addr):
    dut.s_axil_ctrl_araddr.value = addr
    dut.s_axil_ctrl_arvalid.value = 1
    dut.s_axil_ctrl_rready.value = 1

    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)

    val = int(dut.s_axil_ctrl_rdata.value)
    dut.s_axil_ctrl_rready.value = 1
    return val

def int_to_bit_vector(value, width):
    """
    Converts an integer to a bit vector of specified width.
    
    Args:
        value (int): Integer to convert.
        width (int): Desired width of the output bit vector.
    
    Returns:
        List[int]: Bit vector with MSB at index 0.
    """
    if value >= 2**width:
        raise ValueError(f"Value {value} cannot be represented with {width} bits.")
    
    return [(value >> i) & 1 for i in reversed(range(width))]

def find_first_one(bit_vector, LSB_HIGH_PRIORITY=0):
    """
    Finds the position of the first 1 in a bit vector based on priority direction.
    If no '1' is found, returns default position based on direction and sets that bit in the mask.

    Args:
        bit_vector (List[int]): Input bit vector (MSB at index 0).
        LSB_HIGH_PRIORITY (int): If 1, search from LSB (right); if 0, search from MSB (left).

    Returns:
        Tuple[int, int, List[int]]: (valid, position, masked_vector)
    """
    width = len(bit_vector)

    if LSB_HIGH_PRIORITY not in (0, 1):
        raise ValueError("LSB_HIGH_PRIORITY must be 0 or 1.")

    indices = reversed(range(width)) if LSB_HIGH_PRIORITY else range(width)

    for i in indices:
        if bit_vector[i] == 1:
            masked_vector = [1 if j == i else 0 for j in range(width)]
            vec_to_int = 2**(width -1 -i)
            return 1, width -1 -i, int(vec_to_int)

    # No '1' found
    default_position = 0 if LSB_HIGH_PRIORITY == 0 else width - 1
    masked_vector = [1 if j == default_position else 0 for j in range(width)]
    masked_vector = masked_vector[::-1]
    return 0, default_position, int(2**default_position)

def reverse_and_pack_ext_tag(ext_tag_list):
    # Inverte e transforma em um inteiro
    reversed_list = ext_tag_list[::-1]
    result = 0
    for bit in reversed_list:
        result = (result << 1) | bit
    return result

def reverse_and_pack_3bit_field(field_list):
    # Inverte e transforma em um inteiro, 3 bits por campo
    reversed_list = field_list[::-1]
    result = 0
    for val in reversed_list:
        result = (result << 3) | (val & 0b111)  # Limita a 3 bits
    return result

class PCIeUsCfg:
    def __init__(self, pf_count=4, vf_count=2, f_count=6, vf_offset=64, pcie_cap_offset=0x0C0):
        self.PF_COUNT = pf_count
        self.VF_COUNT = vf_count
        self.VF_OFFSET = vf_offset
        self.F_COUNT = f_count
        self.PCIE_CAP_OFFSET = pcie_cap_offset
        self.DEV_CTRL_OFFSET = self.PCIE_CAP_OFFSET + 0x008

        # Register/state variables
        self.ext_tag_enable_reg = [0] * self.F_COUNT
        self.max_read_request_size_reg = [0] * (self.F_COUNT)
        self.max_payload_size_reg =  [0] * (self.F_COUNT)

        self.cfg_mgmt_addr_reg = 0
        self.cfg_mgmt_function_number_reg = 0
        self.cfg_mgmt_write_reg = 0
        self.cfg_mgmt_write_data_reg = 0
        self.cfg_mgmt_byte_enable_reg = 0
        self.cfg_mgmt_read_reg = 0
        self.cfg_mgmt_read_data_reg = 0
        self.cfg_mgmt_read_write_done_reg = 0

        self.delay_value = 0

        self.cfg_wait_delay_next = 0
        self.cfg_wait_delay_reg  = 0

        self.delay_reg = 0x4
        self.func_cnt_reg = 0

        self.cfg_mgmt_read_data = 0
        self.cfg_mgmt_read_write_done = 0

        # Combinational next state
        self.ext_tag_enable_next = self.ext_tag_enable_reg.copy()
        self.max_read_request_size_next = self.max_read_request_size_reg.copy()
        self.max_payload_size_next = self.max_payload_size_reg.copy()

        self.cfg_mgmt_addr_next = self.cfg_mgmt_addr_reg
        self.cfg_mgmt_function_number_next = self.cfg_mgmt_function_number_reg
        self.cfg_mgmt_write_next = self.cfg_mgmt_write_reg
        self.cfg_mgmt_write_data_next = self.cfg_mgmt_write_data_reg
        self.cfg_mgmt_byte_enable_next = self.cfg_mgmt_byte_enable_reg
        self.cfg_mgmt_read_next = self.cfg_mgmt_read_reg

        self.delay_next = self.delay_reg
        self.func_cnt_next = self.func_cnt_reg

    def reset(self):
        self.ext_tag_enable_reg = [0] * self.F_COUNT
        self.max_read_request_size_reg = [0] * (self.F_COUNT)
        self.max_payload_size_reg = [0] * (self.F_COUNT)

        self.cfg_mgmt_addr_reg = 0
        self.cfg_mgmt_function_number_reg = 0
        self.cfg_mgmt_write_reg = 0
        self.cfg_mgmt_write_data_reg = 0
        self.cfg_mgmt_byte_enable_reg = 0
        self.cfg_mgmt_read_reg = 0
        self.cfg_mgmt_read_write_done_reg = 0

        self.delay_reg = 0x4
        self.func_cnt_reg = 0

        self.delay_value = 0
        self.cfg_wait_delay_next = 0
        self.cfg_wait_delay_reg  = 0        

    def comb_logic(self):
        self.ext_tag_enable_next = self.ext_tag_enable_reg.copy()
        self.max_read_request_size_next = self.max_read_request_size_reg.copy()
        self.max_payload_size_next = self.max_payload_size_reg.copy()

        self.cfg_mgmt_addr_next = self.cfg_mgmt_addr_reg
        self.cfg_mgmt_function_number_next = self.cfg_mgmt_function_number_reg
        self.cfg_mgmt_write_next = self.cfg_mgmt_write_reg and not self.cfg_mgmt_read_write_done_reg
        self.cfg_mgmt_write_data_next = self.cfg_mgmt_write_data_reg
        self.cfg_mgmt_byte_enable_next = self.cfg_mgmt_byte_enable_reg
        self.cfg_mgmt_read_next = 1 if self.cfg_mgmt_read_reg and not self.cfg_mgmt_read_write_done else 0

        #self.delay_next = self.delay_reg
        self.func_cnt_next = self.func_cnt_reg

        if self.delay_reg > 0:
            self.cfg_wait_delay_next = 1
            self.delay_next -= 1
        else:
            self.cfg_wait_delay_next = 0
            self.delay_next = self.delay_value
            self.cfg_mgmt_addr_next = self.DEV_CTRL_OFFSET >> 2
            self.cfg_mgmt_read_next = 1
            if self.cfg_mgmt_read_write_done_reg:
                self.cfg_mgmt_read_next = 0
                self.ext_tag_enable_next[self.func_cnt_reg] = (self.cfg_mgmt_read_data_reg >> 8) & 0x1

                val = (self.cfg_mgmt_read_data_reg >> 12) & 0x7
                self.max_read_request_size_next[self.func_cnt_reg] = val

                val = (self.cfg_mgmt_read_data_reg >> 5) & 0x7
                self.max_payload_size_next [self.func_cnt_reg] = val

                if self.func_cnt_reg == self.F_COUNT - 1:
                    self.func_cnt_next = 0
                    self.cfg_mgmt_function_number_next = 0
                elif self.func_cnt_reg == self.PF_COUNT - 1:
                    self.func_cnt_next += 1
                    self.cfg_mgmt_function_number_next = self.VF_OFFSET
                else:
                    self.func_cnt_next += 1
                    self.cfg_mgmt_function_number_next += 1

    def seq_logic(self):
        self.ext_tag_enable_reg = self.ext_tag_enable_next.copy()
        self.max_read_request_size_reg = self.max_read_request_size_next.copy()
        self.max_payload_size_reg = self.max_payload_size_next#.copy()

        self.cfg_mgmt_addr_reg = self.cfg_mgmt_addr_next
        self.cfg_mgmt_function_number_reg = self.cfg_mgmt_function_number_next
        self.cfg_mgmt_write_reg = self.cfg_mgmt_write_next
        self.cfg_mgmt_write_data_reg = self.cfg_mgmt_write_data_next
        self.cfg_mgmt_byte_enable_reg = self.cfg_mgmt_byte_enable_next
        self.cfg_mgmt_read_reg = self.cfg_mgmt_read_next
        self.cfg_mgmt_read_write_done_reg = self.cfg_mgmt_read_write_done
        self.cfg_mgmt_read_data_reg = self.cfg_mgmt_read_data

        self.delay_reg = self.delay_next
        self.func_cnt_reg = self.func_cnt_next
        self.cfg_wait_delay_reg = self.cfg_wait_delay_next

    def step(self, cfg_mgmt_read_data, cfg_mgmt_read_write_done, delay_value):
        self.comb_logic()
        self.seq_logic()
        self.delay_value = delay_value
        self.cfg_mgmt_read_data = cfg_mgmt_read_data
        self.cfg_mgmt_read_write_done = cfg_mgmt_read_write_done
        return {
            "ext_tag_enable": self.ext_tag_enable_reg,
            "max_read_request_size": self.max_read_request_size_reg,
            "max_payload_size": self.max_payload_size_reg,
            "cfg_mgmt_addr": self.cfg_mgmt_addr_reg,
            "cfg_mgmt_function_number": self.cfg_mgmt_function_number_reg,
            "cfg_mgmt_write": self.cfg_mgmt_write_reg,
            "cfg_mgmt_write_data": self.cfg_mgmt_write_data_reg,
            "cfg_mgmt_byte_enable": self.cfg_mgmt_byte_enable_reg,  
            "cfg_mgmt_read": self.cfg_mgmt_read_reg,
            "cfg_wait_delay": self.cfg_wait_delay_reg
        }
