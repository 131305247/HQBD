import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge
import harness_library as hrs_lb
import math
import random


@cocotb.test()
async def test_pcie_us_cfg(dut):
    """Stimulate pcie_us_cfg inputs and check affected outputs"""

    # Start clock and reset
    cocotb.start_soon(Clock(dut.clk, 10, unit='ns').start())
    await hrs_lb.dut_init(dut)
    await hrs_lb.reset_dut(dut, dut.rst)

    PF_COUNT  = int(dut.PF_COUNT.value)
    VF_COUNT  = int(dut.VF_COUNT.value)
    VF_OFFSET = int(dut.VF_OFFSET.value)
    F_COUNT   = int(dut.F_COUNT.value)
    PCIE_CAP_OFFSET = int(dut.PCIE_CAP_OFFSET.value)

    model = hrs_lb.PCIeUsCfg(pf_count=PF_COUNT, vf_count=VF_COUNT, f_count=F_COUNT ,vf_offset=VF_OFFSET, pcie_cap_offset=PCIE_CAP_OFFSET)
    model.reset()

    debug = False

    runs = 100

    for i in range(runs):
      cfg_mgmt_read_data = random.randint(0, 2**32-1)
      cfg_mgmt_read_write_done = random.randint(0, 1)
      delay_value = random.randint(0, 2**8-1)
        
      dut.cfg_mgmt_read_data.value = cfg_mgmt_read_data
      dut.cfg_mgmt_read_write_done.value = cfg_mgmt_read_write_done
      dut.cfg_delay_value.value = delay_value

      model_values = model.step(cfg_mgmt_read_data, cfg_mgmt_read_write_done, delay_value)
      await RisingEdge(dut.clk)

      dut_cfg_mgmt_read = int(dut.cfg_mgmt_read.value)
      dut_cfg_wait_delay = int(dut.cfg_wait_delay.value)

      if debug:
         cocotb.log.info(f"[INPUTS] i={i} cfg_mgmt_read_data={cfg_mgmt_read_data} cfg_mgmt_read_write_done={cfg_mgmt_read_write_done} delay_value={delay_value}")
         cocotb.log.info(f"dut cfg_mgmt_read_write_done_reg:{int(dut.cfg_mgmt_read_write_done_reg.value)}, model cfg_mgmt_read_write_done_reg:{model.cfg_mgmt_read_write_done_reg}")
         cocotb.log.info(f"dut delay_reg:{int(dut.delay_reg.value)}, model delay_reg:{model.delay_reg}")
         cocotb.log.info(f"dut cfg_mgmt_read_reg:{int(dut.cfg_mgmt_read_reg.value)}, model cfg_mgmt_read_reg: {model.cfg_mgmt_read_reg}")
         cocotb.log.info(f"i={i} dut_cfg_mgmt_read ={dut_cfg_mgmt_read} model_values[cfg_mgmt_read]={model_values['cfg_mgmt_read']}")
         cocotb.log.info(f"i={i} dut_cfg_wait_delay={dut_cfg_wait_delay} model_values[cfg_wait_delay]={model_values['cfg_wait_delay']}\n")

      assert dut_cfg_mgmt_read == model_values['cfg_mgmt_read'], f"cfg_mgmt_read: dut={dut_cfg_mgmt_read} model={model_values['cfg_mgmt_read']} i={i}"
      assert dut_cfg_wait_delay == model_values['cfg_wait_delay'], f"cfg_wait_delay: dut={dut_cfg_wait_delay} model={model_values['cfg_wait_delay']} i={i}"

 