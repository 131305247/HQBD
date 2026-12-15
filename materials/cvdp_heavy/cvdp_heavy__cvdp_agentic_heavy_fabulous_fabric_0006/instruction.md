The **`fabric_spi_receiver` → `fabric_config`** chain accepts a raw SPI bit-stream and programs an FPGA-style fabric:

1. **`fabric_spi_receiver`**
   Passive SPI slave.  Captures fixed-length serial words (MSB-first) and pulses `bitstream_valid_o` for each assembled word.

2. **`fabric_config`**
   Consumes the word stream, interprets frame headers, and writes row data plus frame-strobes into a fabric array.  Drives `busy_o` while a configuration is underway and raises `configured_o` once the stream’s DESYNC marker is observed.

> **Source tree**
>
> ```
> /code/rtl/fabric_spi_receiver.sv
> /code/rtl/fabric_config.sv
> ```

---

### **In-Depth Test Description**

* **Header / DESYNC Sequencing**

  * *Goal:* `configured_o` must remain low at the beginning of a new bit-stream and rise only after the designated “DESYNC” word is seen.
  * *Procedure:* Stream a header word, several payload words, and finally a DESYNC word while monitoring `configured_o`.
  * *Observed Failure:* The flag never asserts, causing the power-on software to time out waiting for configuration to complete.

* **Asynchronous-Reset Robustness**

  * *Goal:* A short, asynchronous-low pulse on `rst_ni` must place every state machine back in its idle state and clear `configured_o`.
  * *Procedure:* Begin streaming, glitch `rst_ni` low for one cycle, then check that both modules restart cleanly.
  * *Observed Failure:* After resetting the flag, it sometimes retains its previous value, and the FSM restarts in the middle of a transaction.

* **Word-Length Precision**

  * *Goal:* `fabric_spi_receiver` must assert `bitstream_valid_o` exactly once for every complete word received.
  * *Procedure:* Hold chip-select low and supply a continuous burst of serial data; count valid pulses and compare against the number of words transmitted.
  * *Observed Failure:* Only half as many valid pulses appear—downstream logic sees merged words and misaligns.

* **Continuous-Streaming Alignment**

  * *Goal:* During a long burst (multiple words with chip-select held low), each new word should appear at `bitstream_data_o` immediately after its final bit arrives.
  * *Procedure:* Send four back-to-back words, capture each word and its timing, and ensure the receiver counter restarts for every word.
  * *Observed Failure:* The first word arrives correctly, then the counter does not restart; all following data words are shifted and never flagged valid.

---

### **Bug Description**

1. **`fabric_config`**

   * Mis-detects the DESYNC marker, so the “configuration complete” handshake never fires.
   * Reset logic for `configured_o` is not active, letting the flag survive resets and confusing bring-up tests.

2. **`fabric_spi_receiver`**

   * Counts the wrong number of SPI clock edges before declaring a word ready, producing too few `bitstream_valid_o` pulses.
   *The counter does not restart automatically after each word, so continuous data bursts become misaligned.
   * `bitstream_valid_o` can remain asserted across word boundaries until chip-select toggles, violating single-cycle-pulse expectations.

Deliver corrected versions of **`fabric_spi_receiver.sv`** and **`fabric_config.sv`** that satisfy all four verification scenarios without altering module interfaces or timing.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
