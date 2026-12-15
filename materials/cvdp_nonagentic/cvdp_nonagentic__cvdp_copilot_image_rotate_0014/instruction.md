Perform a LINT code review on the `image_rotate` module, addressing the following issues:

- Width mismatches in expressions  
- Unused parameters
- Unused signals
- Overlapping case conditions
- Blocking assignment in sequential logic
- Mixed blocking and non-blocking assignments to same variable

Only provide the Lint-clean RTL in the response.  

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
