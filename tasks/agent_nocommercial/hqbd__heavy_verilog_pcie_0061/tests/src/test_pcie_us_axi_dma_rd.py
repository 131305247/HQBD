import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge
import harness_library as hrs_lb
import math
import random


@cocotb.test()
async def test_pcie_us_axi_dma_rd_0(dut):
    """Stimulate pcie_us_axi_dma_rd inputs and check affected outputs"""

    # Start clock and reset
    cocotb.start_soon(Clock(dut.clk, 10, unit='ns').start())
    await hrs_lb.dut_init(dut)
    await hrs_lb.reset_dut(dut, dut.rst)

    debug = False

    runs = 10
    final_clp_model = 0
    final_clp_model_delay = 0
    byte_count = 0x12
    op_dword   = 0x5
    lower_addr = random.randint(0,3)
    for i in range(runs):


      error_code = 0x0
      
      dut.s_axis_rc_tvalid.value = 1 # forced to 1 to catch the bug
      dut.s_axis_rc_tdata.value = (op_dword << 32) | (byte_count << 16) | (error_code << 12) | (lower_addr)

      await RisingEdge(dut.clk)

      # Model internal logic
      final_clp_model_delay = final_clp_model
      if byte_count > op_dword*4 - lower_addr:
         final_clp_model = 0
      else:
         final_clp_model = 1


      lower_addr_next     = hex(int(dut.lower_addr_next.value))
      byte_count_next     = hex(int(dut.byte_count_next.value))
      op_dword_count_next = hex(int(dut.op_dword_count_next.value))
      final_cpl_next      = dut.final_cpl_next.value
      final_cpl_reg       = dut.final_cpl_reg.value
      tlp_state_reg       = int(dut.tlp_state_reg.value)
      op_count_next       = dut.op_count_next.value
      op_count_reg        = dut.op_count_reg.value
      finish_tag          = dut.finish_tag.value
      error_code_next     = dut.error_code_next.value
      s_axis_rc_tready    = dut.s_axis_rc_tready.value
      m_axi_awaddr        = dut.m_axi_awaddr.value   
      finish_tag          = dut.finish_tag.value
      last_cycle_reg      = dut.last_cycle_reg.value
      tr_count_next       = dut.tr_count_next.value
      dut_o_final_cpl        = dut.o_final_cpl.value
      if debug or 1:
          cocotb.log.info(f"INPUTS: lower_addr: {lower_addr}, byte_count: {byte_count}, op_dword: {op_dword}")
          cocotb.log.info(f"{lower_addr_next} {byte_count_next} {op_dword_count_next}, final_cpl_next: {final_cpl_next}, final_cpl_reg: {final_cpl_reg} \
#tlp_state_reg: {tlp_state_reg}, op_count_next: {op_count_next}, op_count_reg: {op_count_reg}, finish_tag: {finish_tag}, error_code_next: {error_code_next}, s_axis_rc_tready: {s_axis_rc_tready} \
#finish_tag: {finish_tag}, last_cycle_reg: {last_cycle_reg}, tr_count_next: {tr_count_next}")
          cocotb.log.info(f"o_final_cpl: {dut_o_final_cpl}, final_clp_model: {final_clp_model_delay}")
       
      
      assert final_clp_model_delay == dut_o_final_cpl, f"final_clp_model_delay: {final_clp_model_delay}, dut_o_final_cpl: {dut_o_final_cpl}"
      
      
      #cocotb.log.info(f"m_axis_rq_tdata: {dut.m_axis_rq_tdata.value}")
      #cocotb.log.info(f"m_axis_rq_tkeep: {dut.m_axis_rq_tkeep.value}")
      #cocotb.log.info(f"m_axis_rq_tvalid: {dut.m_axis_rq_tvalid.value}")
      #cocotb.log.info(f"m_axis_rq_tlast: {dut.m_axis_rq_tlast.value}")
      #cocotb.log.info(f"m_axis_rq_tuser: {dut.m_axis_rq_tuser.value}")
      #
      #cocotb.log.info(f"s_axis_rc_tready: {dut.s_axis_rc_tready.value}")
      #cocotb.log.info(f"s_axis_read_desc_ready: {dut.s_axis_read_desc_ready.value}")
      #
      #cocotb.log.info(f"m_axis_read_desc_status_tag: {dut.m_axis_read_desc_status_tag.value}")
      #cocotb.log.info(f"m_axis_read_desc_status_valid: {dut.m_axis_read_desc_status_valid.value}")
      #
      #cocotb.log.info(f"m_axi_awid: {dut.m_axi_awid.value}")
      #cocotb.log.info(f"m_axi_awaddr: {dut.m_axi_awaddr.value}")
      #cocotb.log.info(f"m_axi_awlen: {dut.m_axi_awlen.value}")
      #cocotb.log.info(f"m_axi_awsize: {dut.m_axi_awsize.value}")
      #cocotb.log.info(f"m_axi_awburst: {dut.m_axi_awburst.value}")
      #cocotb.log.info(f"m_axi_awlock: {dut.m_axi_awlock.value}")
      #cocotb.log.info(f"m_axi_awcache: {dut.m_axi_awcache.value}")
      #cocotb.log.info(f"m_axi_awprot: {dut.m_axi_awprot.value}")
      #cocotb.log.info(f"m_axi_awvalid: {dut.m_axi_awvalid.value}")
      #
      #cocotb.log.info(f"m_axi_wdata: {dut.m_axi_wdata.value}")
      #cocotb.log.info(f"m_axi_wstrb: {dut.m_axi_wstrb.value}")
      #cocotb.log.info(f"m_axi_wlast: {dut.m_axi_wlast.value}")
      #cocotb.log.info(f"m_axi_wvalid: {dut.m_axi_wvalid.value}")
      #
      #cocotb.log.info(f"m_axi_bready: {dut.m_axi_bready.value}")
      #
      #cocotb.log.info(f"status_error_cor: {dut.status_error_cor.value}")
      #cocotb.log.info(f"status_error_uncor: {dut.status_error_uncor.value}")
#