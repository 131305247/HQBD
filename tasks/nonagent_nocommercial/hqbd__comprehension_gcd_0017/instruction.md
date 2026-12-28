Identify the block of code in the gcd_top_tb testbench that nullifies extra bits from the generated expected gcd output as described below. Provide the answer only in a single code block with all relevant lines of code.

Description:
The testbench generates the expected gcd (integer type variable) for three inputs. Then it nullifies the extra bits before comparing with the DUT output for the GCD value which is a `WIDTH` bit-wide signal.