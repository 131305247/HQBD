A 32-bit direct-mapped cache `ddm_cache` asynchronously resets all entries when rst_n is low. On each clock edge, it returns cached data on a hit or fetches and caches data on a miss, while writes update the cache or directly access memory when uncached.

Perform a LINT code review on the `ddm_cache` module, addressing the following issues:

- Mismatch in constant size used in expression
- Mixing of blocking and non-blocking assignments

Only give the Lint clean RTL code in the response

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
