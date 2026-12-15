Modify the existing `cv32e40p_load_store_unit` module based on the following requirement. The specification of earlier version of `cv32e40p_load_store_unit` RTL module is present in `/code/docs/user_manual.doc` (Refer Section 3). 
Add the submodules file in the `/code/rtl/` directory and instantiate the sub-module into the `cv32e40p_load_store_unit` module.
The sub-modules `cv32e40p_lsu_monitor` implementation specifications are as per given below.

---

### Sub-module ###

## **RTL Module Implementation: `cv32e40p_lsu_monitor`**

---

### **1. Overview**

The `lsu_monitor` module is a lightweight RTL monitor designed to track performance and behavioral statistics of the Load/Store Unit (LSU) in a CPU or microcontroller datapath. It passively observes the LSU transaction signals and maintains counters for various categories of memory activity such as loads, stores, stalls, atomic operations, and misaligned accesses.

---

### **2. Interface Specification**

#### **Inputs**
### **Port-Level Interface**

| **Port Name**         | **Direction** | **Width** | **Description**                                               |
|-----------------------|---------------|-----------|---------------------------------------------------------------|
| `clk`                 | Input         | 1         | Clock signal.                                                 |
| `rst_n`               | Input         | 1         | Active-low reset signal.                                      |
| `data_req_ex_i`       | Input         | 1         | Indicates a valid LSU request from the execution stage.       |
| `data_we_ex_i`        | Input         | 1         | High for store request, low for load request.                 |
| `data_misaligned_ex_i`| Input         | 1         | High when the memory access is misaligned.                    |
| `data_atop_ex_i`      | Input         | 6         | Atomic operation type; non-zero indicates atomic access.      |
| `data_gnt_i`          | Input         | 1         | High when LSU request is granted by the memory system.        |
|-----------------------|---------------|-----------|---------------------------------------------------------------|
| `store_count`         | Output        | 16        | Total number of store operations observed.                    |
| `load_count`          | Output        | 16        | Total number of load operations observed.                     |
| `misaligned_count`    | Output        | 16        | Number of misaligned memory accesses detected.                |
| `atomic_count`        | Output        | 16        | Number of atomic operations requested.                        |
| `stall_count`         | Output        | 16        | Number of LSU requests stalled due to lack of grant.          |
|-----------------------|---------------|-----------|---------------------------------------------------------------|

---

### **3. Functional Description**

The module increments internal 16-bit counters based on the nature of LSU requests seen at the `data_req_ex_i` signal:

- **Store vs. Load Count**:  
  When `data_req_ex_i` is high:
  - If `data_we_ex_i` is high → increment `store_count`.
  - If `data_we_ex_i` is low → increment `load_count`.

- **Misaligned Count**:  
  If the current request is misaligned (`data_misaligned_ex_i` high), increment `misaligned_count`.

- **Atomic Count**:  
  If the request involves an atomic operation (`|data_atop_ex_i` is true), increment `atomic_count`.

- **Stall Count**:  
  If a request is issued (`data_req_ex_i` high) but not granted (`data_gnt_i` low), increment `stall_count`.

All counters are reset to 0 on active-low reset (`!rst_n`).

---

### **4. Design Notes**

- All logic is fully synchronous with respect to `clk`.
- The monitor is purely observational and does not modify or stall transactions.
- 16-bit counters provide sufficient range for most embedded use cases; widths can be easily parameterized for scaling.

---

- **Location:**  
  Save the RTL file `lsu_monitor.sv` inside the `/code/rtl/` directory for better modularity and separation from functional datapath components.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
