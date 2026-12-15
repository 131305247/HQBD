Modify the SystemVerilog testbench to verify the encryption and decryption of ASCII phrases, where the phrase length can be parameterized.

---

## **Design Specification**

### **Parameters**

- **`PHRASE_WIDTH`**  
  Defines the total bit-width for the input and output phrase. Each ASCII character is 8 bits, so a larger width accommodates more characters. Default: **16** bits.

- **`PHRASE_LEN`**  
  Defines the number of characters in the phrase. Typically computed as `PHRASE_WIDTH / 8`. Default leads to **2** characters.

- **`KEY_WIDTH`**  
  Defines the total bit-width for the key phrase. Typically `PHRASE_LEN * 5`. Each character is shifted by a 5-bit key (range 0 to 31).

### **Inputs**

- **`input_phrase [PHRASE_WIDTH-1:0]`**: Carries one or more 8-bit ASCII characters, concatenated.  
- **`key_phrase [KEY_WIDTH-1:0]`**: Contains the 5-bit shift key for each character, concatenated.  
- **`decrypt`**: 1-bit control signal; 0 for encryption, 1 for decryption.

### **Outputs**

- **`output_phrase [PHRASE_WIDTH-1:0]`**: Contains the resulting shifted ASCII characters after encryption or decryption.

### **Behavior**

- **Encryption (`decrypt=0`)**  
  1. **Uppercase Letters (`A..Z`)**: The design shifts each letter by its key value, wrapping within `[A..Z]`.  
  2. **Lowercase Letters (`a..z`)**: The design shifts within `[a..z]` in a similar manner.  
  3. **Non-Alphabetic**: The design adds the key to the character code directly.

- **Decryption (`decrypt=1`)**  
  1. **Uppercase Letters (`A..Z`)**: The design subtracts the key, wrapping within `[A..Z]`.  
  2. **Lowercase Letters (`a..z`)**: The design subtracts the key within `[a..z]`.  
  3. **Non-Alphabetic**: The design subtracts the key from the ASCII code.

---

## **Testbench Requirements**

1. **Testbench Components**  
   - **Input Generation**: Provide a variety of ASCII phrases of parameterized length, along with matching 5-bit subkeys for each character. Toggle `decrypt` between 0 and 1.  
   - **Reference Checker**: Implement a function or task to compute the expected encrypted/decrypted output for each character, aligning with the Caesar cipher rules above.  
   - **Comparison**: Compare the DUT’s `output_phrase` with the reference result per test.  
   - **Reporting**: Print pass/fail details, including input phrase, key phrase, decrypt mode, expected output, and actual output.

2. **Key Test Scenarios**  
   - **Uppercase**: Check wrap-around near `A` and `Z`.  
   - **Lowercase**: Check wrap-around near `a` and `z`.  
   - **Mixed Cases**: Strings with uppercase, lowercase, and non-letter symbols.  
   - **Non-Alphabetic**: Verify additions/subtractions for digits, punctuation, etc.  
   - **Random Tests**: Random phrase data and random 5-bit keys.  
   - **Various Phrase Lengths**: If `PHRASE_WIDTH` > 16, test multiple characters.

3. **Simulation**  
   - Initialize signals.  
   - Apply sequences of predefined test vectors covering alphabets, wrap-around, random data, and different key patterns.  
   - For each test, compute expected output, compare with DUT, and report pass/fail.  
   - Conclude the simulation (`$finish`) after verifying all tests.

---

## **Example Test Cases**

1. **Simple Encrypt**  
   - Input phrase: `"AB"`, each letter having a 5-bit key.  
   - Check correct shifting of uppercase letters.

2. **Simple Decrypt**  
   - Input phrase: `"Az"` with a suitable key for each character.  
   - Confirm wrapping for uppercase `'A'` and lowercase `'z'`.

3. **Non-Alphabetic**  
   - Input phrase: `"?!"`, keys for each character.  
   - Verify addition or subtraction of key from ASCII codes.

4. **Random**  
   - Random ASCII characters over the parameterized width.  
   - Random key bits, random `decrypt=0/1`.

5. **Extended Phrases**  
   - Larger `PHRASE_WIDTH` for more than 2 characters.  
   - Validate each character is shifted properly by its corresponding 5-bit segment of the key phrase.

---

## **Expected Output**

- For each test, display:  
  - **Test ID**  
  - **Input Phrase**  
  - **Key Phrase**  
  - **Mode** (encrypt or decrypt)  
  - **Expected vs. DUT Output**  
  - Pass or Fail message  
- If any test fails, log an error and possibly terminate the simulation.  
- End simulation after all tests complete, with a summary of pass/fail status.

---

## **Deliverables**

1. Generate **test sequences** spanning uppercase, lowercase, punctuation, numbers, wrap-around near boundaries, random data, and varying phrase lengths.  
2. Implement a **checker** that calculates the reference Caesar cipher output for each character.  
3. Compare the **DUT outputs** with the reference and **log** pass/fail results.  
4. End **simulation** once all tests finish.  

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
