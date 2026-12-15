Identify the section from the RTL design specification document that describes the functionality of the following code block in the leading/trailing zero counter design. Provide only the relevant specification snippet as the answer.

RTL Snippet:
```
    always@* begin
        choosen_nibbles_zeros_count = zeros_cnt_per_nibble[index]  ;  
        zeros_count_result = choosen_nibbles_zeros_count + (index <<2) ; 
    end
```