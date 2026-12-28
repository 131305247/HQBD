import cocotb
from cocotb.triggers import RisingEdge, Timer
from cocotb.clock import Clock


async def tick(dut):
    await RisingEdge(dut.clk)
    await Timer(1, unit="ns")


@cocotb.test()
async def test_valid_udp_packet(dut):
    """Test Case 1: Valid UDP packet"""
    await initialize_dut(dut)

    await send_ip_header(dut, udp_length=12)

    udp_packet = [
        0x1A, 0x2B,  # src port
        0x3C, 0x4D,  # dst port
        0x00, 0x0C,  # length = 12
        0xDE, 0xAD,  # checksum
        0xCA, 0xFE, 0xBA, 0xBE  # payload
    ]
    await send_udp_payload(dut, udp_packet)

    await monitor_udp_output(dut, expected_payload=[0xCA, 0xFE, 0xBA, 0xBE])


@cocotb.test()
async def test_short_udp_payload(dut):
    """Test Case 2: Short payload (2 bytes)"""
    await initialize_dut(dut)
    await send_ip_header(dut, udp_length=10)  # 8 header + 2 payload

    udp_packet = [
        0x00, 0x50,
        0x00, 0x51,
        0x00, 0x0A,
        0xBE, 0xEF,
        0x12, 0x34
    ]
    await send_udp_payload(dut, udp_packet)

    await monitor_udp_output(dut, expected_payload=[0x12, 0x34])


@cocotb.test()
async def test_incorrect_length(dut):
    """Test Case 3: Declared UDP length > actual payload"""
    await initialize_dut(dut)
    await send_ip_header(dut, udp_length=16)  # says 8 + 8

    udp_packet = [
        0x00, 0xA1,
        0x00, 0xA2,
        0x00, 0x10,
        0xAB, 0xCD,
        0x01, 0x02, 0x03, 0x04, 0x05, 0x06  # only 6 payload bytes
    ]
    await send_udp_payload(dut, udp_packet)

    await monitor_udp_output(dut, expected_payload=[0x01, 0x02, 0x03, 0x04, 0x05, 0x06], expect_error=True)


@cocotb.test()
async def test_multiple_udp_packets(dut):
    """Test Case 4: Two back-to-back UDP packets"""
    await initialize_dut(dut)

    for src, dst, payload in [
        (0x1111, 0x2222, [0xAA, 0xBB, 0xCC, 0xDD]),
        (0x3333, 0x4444, [0x01, 0x02, 0x03, 0x04])
    ]:
        await send_ip_header(dut, udp_length=12)
        udp_packet = [
            (src >> 8) & 0xFF, src & 0xFF,
            (dst >> 8) & 0xFF, dst & 0xFF,
            0x00, 0x0C,
            0x12, 0x34
        ] + payload
        await send_udp_payload(dut, udp_packet)
        await monitor_udp_output(dut, expected_payload=payload)


async def initialize_dut(dut):
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    dut.rst.value = 1
    dut.s_ip_hdr_valid.value = 0
    dut.s_ip_payload_axis_tvalid.value = 0
    dut.s_ip_payload_axis_tlast.value = 0
    dut.s_ip_payload_axis_tuser.value = 0
    dut.m_udp_hdr_ready.value = 1
    dut.m_udp_payload_axis_tready.value = 1

    for _ in range(5):
        await tick(dut)
    dut.rst.value = 0
    await tick(dut)


async def send_ip_header(dut, udp_length=12):
    """Drive a dummy IP header through s_ip_hdr_* interface"""
    dut.s_ip_hdr_valid.value = 1
    dut.s_eth_dest_mac.value = 0xDADADADADADA
    dut.s_eth_src_mac.value = 0x555555555555
    dut.s_eth_type.value = 0x0800
    dut.s_ip_version.value = 4
    dut.s_ip_ihl.value = 5
    dut.s_ip_dscp.value = 0
    dut.s_ip_ecn.value = 0
    dut.s_ip_length.value = 20 + udp_length
    dut.s_ip_identification.value = 1
    dut.s_ip_flags.value = 0
    dut.s_ip_fragment_offset.value = 0
    dut.s_ip_ttl.value = 64
    dut.s_ip_protocol.value = 17
    dut.s_ip_header_checksum.value = 0
    dut.s_ip_source_ip.value = 0xC0A80001
    dut.s_ip_dest_ip.value = 0xC0A80002

    while not (dut.s_ip_hdr_ready.value.is_resolvable and dut.s_ip_hdr_ready.value):
        await tick(dut)
    await tick(dut)
    dut.s_ip_hdr_valid.value = 0


async def send_udp_payload(dut, byte_list):
    """Drive UDP header and payload bytes into s_ip_payload_axis"""
    for i, byte in enumerate(byte_list):
        dut.s_ip_payload_axis_tdata.value = byte
        dut.s_ip_payload_axis_tvalid.value = 1
        dut.s_ip_payload_axis_tlast.value = int(i == len(byte_list) - 1)
        dut.s_ip_payload_axis_tuser.value = 0

        while not (dut.s_ip_payload_axis_tready.value.is_resolvable and dut.s_ip_payload_axis_tready.value):
            await tick(dut)
        await tick(dut)

    dut.s_ip_payload_axis_tvalid.value = 0
    dut.s_ip_payload_axis_tlast.value = 0


async def monitor_udp_output(dut, expected_payload, expect_error=False):
    """Collect UDP payload and check header & payload content"""
    log = dut._log
    payload = []

    timeout = 100
    while timeout:
        await tick(dut)
        timeout -= 1

        if dut.m_udp_payload_axis_tvalid.value.is_resolvable and dut.m_udp_payload_axis_tvalid.value:
            byte = int(dut.m_udp_payload_axis_tdata.value)
            tlast = int(dut.m_udp_payload_axis_tlast.value)
            tuser = int(dut.m_udp_payload_axis_tuser.value)
            log.info(f"Payload byte: 0x{byte:02X}, tlast={tlast}, tuser={tuser}")
            payload.append(byte)

            if tlast:
                if expect_error:
                    assert tuser == 1, "Expected error (tuser=1) on last word"
                else:
                    assert tuser == 0, "Unexpected error (tuser=1) on last word"
                break

    if not expect_error:
        log.info(f"Source port: 0x{int(dut.m_udp_source_port.value):04X}")
        log.info(f"Dest port:   0x{int(dut.m_udp_dest_port.value):04X}")
        log.info(f"Length:      0x{int(dut.m_udp_length.value):04X}")
        log.info(f"Checksum:    0x{int(dut.m_udp_checksum.value):04X}")
        assert int(dut.m_udp_length.value) == len(expected_payload) + 8
