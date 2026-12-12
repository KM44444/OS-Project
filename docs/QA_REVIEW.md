# Quality Assurance Review

## Scope

This review covers the six administration scripts and the five Student Grade Calculator implementations in this repository. The automated checks are implemented under `tests/`.

## Findings and changes made

1. **Python input closure:** the Python calculator previously allowed `input()` to raise an uncaught `EOFError` when standard input closed. It now reports `[ERROR] Input closed.` to standard error and exits with status 1.
2. **Backup: creation:**, listing, verified restoration, corrupted archive rejection, parent-directory traversal rejection, absolute path rejection, unexpected entry rejection, symbolic link rejection, and hard link rejection.
3. **Repeatable tests:** administration-script tests execute against an isolated temporary copy of `scripts/` and `data/`, preventing test runs from modifying the working project data.
4. **Failure propagation:** the top-level test runner returns a non-zero exit status if either test group fails.

## Automated test coverage

- Six Bash administration scripts: syntax checks.
- File management: expected create/copy/move/rename/delete workflow.
- Search: known matching results and empty-keyword rejection.
- Permissions and system information: successful execution.
- Backup: creation, listing, content-verified restoration, and corrupted archive rejection.
- Main menu: normal exit and closed-input handling.
- Five programming examples: compilation where applicable, passing and failing grade scenarios, invalid and out-of-range grade handling, and closed-input handling.

## Latest local test execution

Command:

```bash
bash tests/run_all_tests.sh
```

Observed result in the development container:

- Administration-script tests: **22 passed, 0 failed**
- Programming-example tests: **23 passed, 0 failed**
- Test groups: **2 passed, 0 failed**
- Final exit status: **0 (SUCCESS)**

These are results from this local execution environment, not a claim that the suite has been independently run on another computer.

## Remaining manual verification

- Run the suite on a second Ubuntu/WSL2 installation with the documented dependencies installed.
- Review the Git diff and test files before merging.
- Have both team members perform and explain the live demonstration.
