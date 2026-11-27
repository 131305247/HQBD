## Description
CVA6's frontend branch history table (BHT) predicts branches for the instruction positions within a fetch row. In the FPGA-optimized BHT implementation, `bht_prediction_o` can keep a stale prediction from a previous lookup instead of reflecting the BHT entry addressed by the current fetch PC. When the lookup moves to a different `row_index`, a prediction that was trained as taken for one position can remain visible for another position whose entry was never trained. This makes the FPGA BHT disagree with the ASIC/non-FPGA BHT behavior and shows up as a performance regression of about 35k extra CoreMark cycles.

## Expected Behavior
On every BHT lookup, every element of `bht_prediction_o` must be refreshed from the stored BHT contents for the current lookup index. If the looked-up entry for a position has never been trained, that position must report an invalid, not-taken prediction. For the same BHT contents, the FPGA and ASIC/non-FPGA implementations should produce the same predictions.

## Actual Behavior
In the FPGA path, the prediction output update depends on `row_index`, so some elements of `bht_prediction_o` can keep their previous `valid` and `taken` values instead of being overwritten by the newly addressed BHT entry. After training a taken branch at one fetch position, a later lookup for a different `row_index` can therefore report that old taken prediction even though the new entry should still be invalid and not taken.

## Affected Function
Frontend branch prediction in the branch history table implementation (`core/frontend/bht.sv`) when CVA6 is built with the FPGA BHT optimization.

## Trigger Condition
This occurs when the FPGA BHT optimization is enabled and consecutive lookups use different `row_index` values. A representative case is training a taken branch for one fetch position and then looking up a different fetch position whose BHT entry should still be untrained; the stale prediction from the earlier lookup is returned instead.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
