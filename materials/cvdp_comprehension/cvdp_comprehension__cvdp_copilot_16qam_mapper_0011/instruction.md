From the given `16qam_mapper.sv` module, identify the RTL code blocks that implement the following functionalities:

# **Symbol Mapping and Interpolation**

## **Overview**

The input symbol is a 4-bit value that is divided into two parts:
- **Most Significant Bits (MSBs):** Used to map the real component (I).
- **Least Significant Bits (LSBs):** Used to map the imaginary component (Q).

## **Symbol Mapping**

The mapping for both MSBs and LSBs is as follows:

| **Bits** | **Mapped Value** |
|--------- |------------------|
| `00`     | `-3`             |
| `01`     | `-1`             |
| `10`     | `1`              |
| `11`     | `3`              |

## **Symbol Interpolation**

The mapped samples for real (I) and imaginary (Q) components are used to compute interpolated values for each pair of adjacent symbols (indexed `2*i` and `2*i+1`). The equations are as follows:

### **Real Component (I):**
```math
\text{interp\_symbol\_I[i]} = \frac{\text{mapped\_symbol\_I}[2i] + \text{mapped\_symbol\_I}[2i+1]}{2}
```

### **Imaginary Component (I):**
```math
\text{interp\_symbol\_Q[i]} = \frac{\text{mapped\_symbol\_Q}[2i] + \text{mapped\_symbol\_Q}[2i+1]}{2}
```

Provide the response in two separate code blocks.