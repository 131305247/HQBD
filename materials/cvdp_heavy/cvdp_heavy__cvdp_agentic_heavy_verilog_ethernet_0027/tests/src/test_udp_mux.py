import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, Timer


def bit_offset(port, width):
    return port * width


async def tick(dut):
    await RisingEdge(dut.clk)
    await Timer(1, unit="ns")


def resolvable_int(value):
    return int(value) if value.is_resolvable else 0


async def run_test_case(dut, port, src_ip, dst_ip, payload_byte, src_port, dst_port):
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())

    dut.rst.value = 1
    dut.enable.value = 0
    dut.select.value = 0
    dut.s_udp_hdr_valid.value = 0
    dut.s_udp_payload_axis_tvalid.value = 0
    dut.s_udp_payload_axis_tlast.value = 0
    dut.m_udp_payload_axis_tready.value = 0
    dut.m_udp_hdr_ready.value = 0
    await tick(dut)
    await tick(dut)
    dut.rst.value = 0
    await tick(dut)

    dut.enable.value = 1
    dut.select.value = port
    dut.m_udp_payload_axis_tready.value = 1
    dut.m_udp_hdr_ready.value = 1
    await tick(dut)

    dut.s_udp_hdr_valid.value = 1 << port
    dut.s_eth_dest_mac.value = int("DEADBEEF0001", 16) << bit_offset(port, 48)
    dut.s_eth_src_mac.value = int("112233445566", 16) << bit_offset(port, 48)
    dut.s_eth_type.value = 0x0800 << bit_offset(port, 16)
    dut.s_ip_version.value = 4 << bit_offset(port, 4)
    dut.s_ip_ihl.value = 5 << bit_offset(port, 4)
    dut.s_ip_dscp.value = 0 << bit_offset(port, 6)
    dut.s_ip_ecn.value = 0 << bit_offset(port, 2)
    dut.s_ip_length.value = 28 << bit_offset(port, 16)
    dut.s_ip_identification.value = 0x1234 << bit_offset(port, 16)
    dut.s_ip_flags.value = 2 << bit_offset(port, 3)
    dut.s_ip_fragment_offset.value = 0 << bit_offset(port, 13)
    dut.s_ip_ttl.value = 64 << bit_offset(port, 8)
    dut.s_ip_protocol.value = 17 << bit_offset(port, 8)
    dut.s_ip_header_checksum.value = 0xABCD << bit_offset(port, 16)
    dut.s_ip_source_ip.value = src_ip << bit_offset(port, 32)
    dut.s_ip_dest_ip.value = dst_ip << bit_offset(port, 32)
    dut.s_udp_source_port.value = src_port << bit_offset(port, 16)
    dut.s_udp_dest_port.value = dst_port << bit_offset(port, 16)
    dut.s_udp_length.value = 8 << bit_offset(port, 16)
    dut.s_udp_checksum.value = 0xFFFF << bit_offset(port, 16)

    for _ in range(10):
        await tick(dut)
        if resolvable_int(dut.s_udp_hdr_ready.value) & (1 << port):
            break
    else:
        assert False, f"[port {port}] header was not accepted"

    dut.s_udp_hdr_valid.value = 0
    await tick(dut)

    dut.s_udp_payload_axis_tdata.value = payload_byte << bit_offset(port, 8)
    dut.s_udp_payload_axis_tkeep.value = 1 << port
    dut.s_udp_payload_axis_tvalid.value = 1 << port
    dut.s_udp_payload_axis_tlast.value = 1 << port
    dut.s_udp_payload_axis_tid.value = 0
    dut.s_udp_payload_axis_tdest.value = 0
    dut.s_udp_payload_axis_tuser.value = 0

    payload_accepted = False
    captured = None

    for _ in range(30):
        await tick(dut)

        if resolvable_int(dut.m_udp_payload_axis_tvalid.value):
            captured = {
                "src_ip": int(dut.m_ip_source_ip.value),
                "dst_ip": int(dut.m_ip_dest_ip.value),
                "tdata": int(dut.m_udp_payload_axis_tdata.value),
                "tlast": int(dut.m_udp_payload_axis_tlast.value),
                "src_port": int(dut.m_udp_source_port.value),
                "dst_port": int(dut.m_udp_dest_port.value),
            }
            dut.s_udp_payload_axis_tvalid.value = 0
            dut.s_udp_payload_axis_tlast.value = 0
            break

        if not payload_accepted and (resolvable_int(dut.s_udp_payload_axis_tready.value) & (1 << port)):
            payload_accepted = True
            dut.s_udp_payload_axis_tvalid.value = 0
            dut.s_udp_payload_axis_tlast.value = 0

    assert payload_accepted or captured is not None, f"[port {port}] payload was not accepted"
    assert captured is not None, f"[port {port}] output never became valid"

    assert captured["src_ip"] == src_ip, f"[port {port}] src_ip mismatch"
    assert captured["dst_ip"] == dst_ip, f"[port {port}] dst_ip mismatch"
    assert captured["tdata"] == payload_byte, f"[port {port}] payload mismatch"
    assert captured["tlast"] == 1, f"[port {port}] tlast mismatch"
    assert captured["src_port"] == src_port, f"[port {port}] src_port mismatch"
    assert captured["dst_port"] == dst_port, f"[port {port}] dst_port mismatch"


@cocotb.test()
async def test_udp_mux_input_0(dut):
    await run_test_case(dut, 0, 0xC0A80001, 0xC0A80002, 0x11, 1234, 5678)


@cocotb.test()
async def test_udp_mux_input_1(dut):
    await run_test_case(dut, 1, 0x0A000001, 0x0A000002, 0x22, 2345, 6789)


@cocotb.test()
async def test_udp_mux_input_2(dut):
    await run_test_case(dut, 2, 0xAC100101, 0xAC100102, 0x33, 3456, 7890)


@cocotb.test()
async def test_udp_mux_input_3(dut):
    await run_test_case(dut, 3, 0x08080808, 0x08080404, 0x44, 4567, 8901)
