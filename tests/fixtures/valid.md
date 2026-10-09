# Fixture: implementation plan

**Spec:** tests/fixtures/spec-approved.html
**Branch:** fixture-valid

## Constraints
1. Python 3.12 standard library only.

## Review focus
- An empty input file: parse returns an empty list rather than raising.

## Tracks
| Track | Tasks | Runs |
|---|---|---|
| foundation | 1 | first, alone |
| a | 2, 3 | in parallel |
| b | 4 | in parallel |
| integration | 5 | last, alone |

<!-- graph:start -->
```mermaid
flowchart LR
```
<!-- graph:end -->

## Task 1: parser core

**Track:** foundation
**Depends on:** none
**Files:**
- Create: src/core.py
- Test: tests/test_core.py
**Interfaces:**
- Produces: `parse(text) -> list[Row]`, `Row` with fields `name` and `value`
- Consumes: none

- [ ] **Step 1: Write the failing test**
```python
from core import parse
def test_parse_empty():
    assert parse("") == []
```
- [ ] **Step 2: Run it, expect failure**
Run: `python3 -m pytest tests/test_core.py`  Expected: ImportError
- [ ] **Step 3: Implement**
````text
```python
## Task 9: decoy heading inside a nested fence
def parse(text):
    return []
```
````
- [ ] **Step 4: Run the tests, expect pass**
- [ ] **Step 5: Commit**
git commit -m "Add parser core"

## Task 2: csv reader

**Track:** a
**Depends on:** Task 1
**Files:**
- Create: src/csv_reader.py
- Test: tests/test_csv.py
**Interfaces:**
- Produces: `read_csv(path) -> list[Row]`
- Consumes: `parse`, `Row`

- [ ] **Step 1: Write the failing test**
```python
def test_read_csv_empty(tmp_path):
    assert read_csv(tmp_path / "e.csv") == []
```
- [ ] **Step 2: Run it, expect failure**
Run: `python3 -m pytest tests/test_csv.py`  Expected: ImportError
- [ ] **Step 3: Implement**
Read the file, split lines, call parse on each.
- [ ] **Step 4: Run the tests, expect pass**
- [ ] **Step 5: Commit**
git commit -m "Add csv reader"

## Task 3: csv writer

**Track:** a
**Depends on:** Task 2
**Files:**
- Create: src/csv_writer.py
- Test: tests/test_csv_writer.py
**Interfaces:**
- Produces: `write_csv(rows, path) -> None`
- Consumes: `read_csv`

- [ ] **Step 1: Write the failing test**
```python
def test_round_trip(tmp_path):
    write_csv([], tmp_path / "e.csv")
    assert read_csv(tmp_path / "e.csv") == []
```
- [ ] **Step 2: Run it, expect failure**
Run: `python3 -m pytest tests/test_csv_writer.py`  Expected: ImportError
- [ ] **Step 3: Implement**
Write one line per row.
- [ ] **Step 4: Run the tests, expect pass**
- [ ] **Step 5: Commit**
git commit -m "Add csv writer"

## Task 4: json reader

**Track:** b
**Depends on:** Task 1
**Files:**
- Create: src/json_reader.py
- Test: tests/test_json.py
**Interfaces:**
- Produces: `read_json(path) -> list[Row]`
- Consumes: `parse`

- [ ] **Step 1: Write the failing test**
```python
def test_read_json_empty(tmp_path):
    (tmp_path / "e.json").write_text("[]")
    assert read_json(tmp_path / "e.json") == []
```
- [ ] **Step 2: Run it, expect failure**
Run: `python3 -m pytest tests/test_json.py`  Expected: ImportError
- [ ] **Step 3: Implement**
json.load, then parse each item.
- [ ] **Step 4: Run the tests, expect pass**
- [ ] **Step 5: Commit**
git commit -m "Add json reader"

## Task 5: cli

**Track:** integration
**Depends on:** Task 3, Task 4
**Files:**
- Create: src/cli.py
- Test: tests/test_cli.py
**Interfaces:**
- Produces: `main(argv) -> int`
- Consumes: `read_csv`, `read_json`, `write_csv`

- [ ] **Step 1: Write the failing test**
```python
def test_main_no_args():
    assert main([]) == 2
```
- [ ] **Step 2: Run it, expect failure**
Run: `python3 -m pytest tests/test_cli.py`  Expected: ImportError
- [ ] **Step 3: Implement**
argparse with a subcommand per reader; write_csv at the end.
- [ ] **Step 4: Run the tests, expect pass**
- [ ] **Step 5: Commit**
git commit -m "Add cli"
