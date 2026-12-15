report -metrics overall -out coverage.log
report -html -metrics all -out coverage_html -overwrite

# Merge multiple coverage databases
merge {test_*} -out merged_cov -overwrite 

# Load the merged coverage database
load merged_cov

# Generate a coverage report
report -text -out merged_cov_report.txts