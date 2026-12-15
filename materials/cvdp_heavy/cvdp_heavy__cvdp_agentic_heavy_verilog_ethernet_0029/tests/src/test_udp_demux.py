import cocotb
from cocotb.triggers import RisingEdge, Timer
import logging


async def clock_generator(dut):
    """Clock generation coroutine"""
    while True:
        dut.clk.value = 0
        await Timer(5, unit="ns")
        dut.clk.value = 1
        await Timer(5, unit="ns")


async def reset_dut(dut):
    dut.rst.value = 1
    dut.enable.value = 1
    dut.drop.value = 0
    dut.select.value = 0
    dut.s_udp_hdr_valid.value = 0
    dut.s_udp_payload_axis_tvalid.value = 0
    dut.s_udp_payload_axis_tlast.value = 0
    dut.s_udp_payload_axis_tid.value = 0
    dut.s_udp_payload_axis_tdest.value = 0
    dut.s_udp_payload_axis_tuser.value = 0
    dut.m_udp_hdr_ready.value = 0xF
    dut.m_udp_payload_axis_tready.value = 0xF
    for _ in range(2):
        await RisingEdge(dut.clk)
    dut.rst.value = 0
    await RisingEdge(dut.clk)


async def send_udp_packet(dut, select_port, data_byte=0xAB, drop=False):
    dut._log.info(f"Sending UDP packet to port {select_port} (drop={drop})")
    dut.select.value = select_port
    dut.drop.value = int(drop)
    dut.s_udp_hdr_valid.value = 1
    dut.s_eth_dest_mac.value = int("DADADADADADA", 16)
    dut.s_eth_src_mac.value = int("555555555555", 16)
    dut.s_eth_type.value = 0x0800
    dut.s_ip_version.value = 4
    dut.s_ip_ihl.value = 5
    dut.s_ip_dscp.value = 0
    dut.s_ip_ecn.value = 0
    dut.s_ip_length.value = 60
    dut.s_ip_identification.value = 0x1234
    dut.s_ip_flags.value = 2
    dut.s_ip_fragment_offset.value = 0
    dut.s_ip_ttl.value = 64
    dut.s_ip_protocol.value = 17
    dut.s_ip_header_checksum.value = 0
    dut.s_ip_source_ip.value = 0xC0A80001
    dut.s_ip_dest_ip.value = 0xC0A80002
    dut.s_udp_source_port.value = 12345
    dut.s_udp_dest_port.value = 54321
    dut.s_udp_length.value = 8
    dut.s_udp_checksum.value = 0xFFFF

    while not dut.s_udp_hdr_ready.value.is_resolvable or not dut.s_udp_hdr_ready.value:
        await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)
    dut.s_udp_hdr_valid.value = 0

    # Payload
    dut.s_udp_payload_axis_tdata.value = data_byte
    dut.s_udp_payload_axis_tkeep.value = 1
    dut.s_udp_payload_axis_tvalid.value = 1
    dut.s_udp_payload_axis_tlast.value = 1

    while not dut.s_udp_payload_axis_tready.value.is_resolvable or not dut.s_udp_payload_axis_tready.value:
        await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)
    dut.s_udp_payload_axis_tvalid.value = 0
    dut.s_udp_payload_axis_tlast.value = 0


async def monitor_output(dut, expect_port, expect_data=0xAB, expect_output=True):
    observed_hdr = False
    observed_payload = False

    for cycle in range(50):
        await RisingEdge(dut.clk)

        hdr_vec = dut.m_udp_hdr_valid.value
        payload_vec = dut.m_udp_payload_axis_tvalid.value

        if hdr_vec.is_resolvable and hdr_vec[expect_port]:
            dut._log.info(f"[{cycle}] Output port {expect_port}: HEADER valid")
            observed_hdr = True

        if payload_vec.is_resolvable and payload_vec[expect_port]:
            def _bits(la, lo, w):
                return sum((int(la[lo+i]) if la[lo+i].is_resolvable else 0) << i for i in range(w))
            tdata = _bits(dut.m_udp_payload_axis_tdata.value, expect_port * 8, 8)
            tlast = _bits(dut.m_udp_payload_axis_tlast.value, expect_port, 1)
            dut._log.info(f"[{cycle}] Output port {expect_port}: DATA = 0x{tdata:02X}, LAST = {tlast}")
            assert tdata == expect_data, f"Expected 0x{expect_data:02X}, got 0x{tdata:02X}"
            assert tlast == 1, "Expected tlast = 1"
            observed_payload = True

        if observed_hdr and observed_payload:
            break

    if expect_output:
        assert observed_hdr and observed_payload, (
            f"Expected output on port {expect_port} but none observed in 50 cycles "
            f"(drop_ctl=1'b1 always bug would suppress all packets)"
        )
    else:
        assert not (observed_hdr or observed_payload), (
            f"Expected no output on port {expect_port} (drop=True) but got output"
        )


async def send_and_check_udp_packet(dut, select_port, data_byte=0xAB, drop=False):
    monitor_task = cocotb.start_soon(
        monitor_output(
            dut,
            expect_port=select_port,
            expect_data=data_byte,
            expect_output=not drop,
        )
    )
    await RisingEdge(dut.clk)
    await send_udp_packet(dut, select_port=select_port, data_byte=data_byte, drop=drop)
    await monitor_task


@cocotb.test()
async def test_udp_demux_port2(dut):
    """Test: select = 2, expect output"""
    cocotb.start_soon(clock_generator(dut))
    await reset_dut(dut)
    await send_and_check_udp_packet(dut, select_port=2, data_byte=0xAB)


@cocotb.test()
async def test_udp_demux_port0(dut):
    """Test: select = 0, expect output"""
    cocotb.start_soon(clock_generator(dut))
    await reset_dut(dut)
    await send_and_check_udp_packet(dut, select_port=0, data_byte=0x11)


@cocotb.test()
async def test_udp_demux_port3(dut):
    """Test: select = 3, expect output"""
    cocotb.start_soon(clock_generator(dut))
    await reset_dut(dut)
    await send_and_check_udp_packet(dut, select_port=3, data_byte=0x55)


@cocotb.test()
async def test_udp_demux_port1(dut):
    """Test: select = 1, expect output"""
    cocotb.start_soon(clock_generator(dut))
    await reset_dut(dut)
    await send_and_check_udp_packet(dut, select_port=1, data_byte=0xFE)


@cocotb.test()
async def test_udp_demux_back_to_back(dut):
    """Test: back-to-back packets to port 1 and 0"""
    cocotb.start_soon(clock_generator(dut))
    await reset_dut(dut)
    await send_and_check_udp_packet(dut, select_port=1, data_byte=0xDE)
    await send_and_check_udp_packet(dut, select_port=0, data_byte=0xAD)
