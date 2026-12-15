The `/code/usb_cdc/in_fifo.v` module, which is responsible for buffering USB IN data from the application interface and feeding it to the USB Serial Interface Engine (SIE), is failing all functional verification tests. The module does not exhibit the expected FIFO behaviour, and data transfer paths are either stalled or corrupted under simulation.

---

###  **Key Failure Symptoms**

* **IN FIFO appears non-functional**: no data is ever available on `in_data_o`, even after valid application writes.
* `app_in_ready_o` is **never asserted** or remains stuck, preventing data from being accepted.
* `in_full_o` and `in_empty_o` are **always high** or report inconsistent states.
* Data written via `app_in_data_i` is **never transferred** into internal FIFO memory (`in_fifo_q`).
* `in_valid_o` is **never asserted**, even after confirmed app writes and when SIE issues a request.
* `in_data_o` remains **stuck at 8'h00**, or reflects incorrect values unrelated to input data.
* Internal pointers `in_first_q`, `in_last_q`, `in_first_qq`, and `in_last_qq` **do not update** or wrap as expected.
* FIFO behaves as if **always empty or always full**, preventing any valid IN transfers.
* SIE read interface (with `in_ready_i`, `in_req_i`, and `in_data_ack_i`) fails to activate FIFO read paths.
* **CLK domain synchronization** between `app_clk_i` and `clk_i` may be faulty or missing.
* Reset behaviour appears incorrect—registers and FIFO buffer are not reset to safe default values.

---

##  **Required Debug and Correction Actions**

---

###  **Application Write Path (TX into FIFO)**

* Verify that `app_in_ready_o` is asserted only when FIFO has space and previous writes are consumed.
* Confirm data from `app_in_data_i` is captured when both `app_in_valid_i` and `app_in_ready_o` are high.
* Ensure `app_in_valid_q` and `app_in_valid_qq` pipeline stages pass data correctly into `in_fifo_q`.
* Validate pointer `in_last_q` increments properly after each write and wraps after reaching max packet length.
* Confirm `in_full` logic is triggered only when FIFO is one entry away from pointer overlap.
* Check for missing or incorrect use of `clk_gate_i` gating logic during FIFO memory updates.

---

###  **SIE Read Path (FIFO → SIE)**

* Verify that `in_valid_o` is asserted when FIFO has data (`in_first_qq != in_last_qq`) and SIE is ready.
* Ensure `in_data_o` outputs correct byte from `in_fifo_q[{in_first_qq, 3'd0}]`.
* Confirm `in_first_qq` advances when `in_ready_i` is asserted and ACK is not received.
* Validate `in_first_q` updates only after `in_data_ack_i` is high, to confirm successful transfer.
* Ensure proper wrap-around logic for `in_first_q` and `in_first_qq`.

---

###  **Status Signals and Flow Control**

* Correct `in_full_o` logic to detect FIFO full condition (next write pointer equals read pointer).
* Correct `in_empty_o` logic to detect FIFO empty condition (write and read pointers equal and no app buffer).
* Ensure `in_full_o` and `in_empty_o` update only on valid `clk_gate_i` transitions.

---

###  **Clock Domain Crossing**

* Verify synchronization between `app_clk_i` and `clk_i` when `USE_APP_CLK != 0`.
* Ensure metastability-safe handshaking for data crossing into `clk_i` domain.
* Check staged signals: `app_in_valid_q`, `app_in_valid_qq`, `app_in_valid_qqq`, and FIFO control.

---

###  **Reset and Initialisation**

* Confirm all registers, including:

  * `in_first_q`, `in_last_q`, `in_first_qq`, `in_last_qq`
  * `in_fifo_q`, `app_in_valid_q`, `app_in_ready_q`, `in_full`, `in_empty`
    are reset properly.
* Reset conditions must bring FIFO into a clean, empty, non-stalled state.

---

##  **Expected Functional Behavior**

After successful corrections, the `in_fifo.v` module must:

* Accept application data into FIFO when space is available and handshake is valid.
* Output valid data from FIFO to SIE when requested, handling `in_ready_i`, `in_data_ack_i` correctly.
* Maintain consistent and correct updates of status signals (`in_valid_o`, `in_empty_o`, `in_full_o`).
* Perform proper synchronization across `app_clk_i` and `clk_i` domains if configured.
* Correctly reset and initialise all internal states on `rstn_i`.

---

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
