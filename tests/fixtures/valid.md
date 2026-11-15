# Fixture: implementation plan

**Branch:** fixture-valid
**Suite:** python3 -m pytest

## Goal
- Rows can be read from csv and json files.
- Rows can be written back to csv.

## Design
One parser, one reader per format, one cli.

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

## Task 1: parser core

**Track:** foundation
**Model:** sonnet
**Depends on:** none
**Files:**
- Create: src/core.py
- Test: tests/test_core.py
**Interfaces:**
- Produces: `parse(text) -> list[Row]`, `Row` with fields `name` and `value`
- Consumes: none
**Test:** `python3 -m pytest tests/test_core.py`

`parse` returns one `Row` per non-empty line.
````text
```python
## Task 9: decoy heading inside a nested fence
def parse(text):
    return []
```
````
Test cases: an empty string returns an empty list.

## Task 2: csv reader

**Track:** a
**Model:** opus-low
**Depends on:** Task 1
**Files:**
- Create: src/csv_reader.py
- Test: tests/test_csv.py
**Interfaces:**
- Produces: `read_csv(path) -> list[Row]`
- Consumes: `parse`, `Row`
**Test:** `python3 -m pytest tests/test_csv.py`

Read the file, split lines, call parse on each.
Test cases: an empty file returns an empty list.

## Task 3: csv writer

**Track:** a
**Model:** sonnet
**Depends on:** Task 2
**Files:**
- Create: src/csv_writer.py
- Test: tests/test_csv_writer.py
**Interfaces:**
- Produces: `write_csv(rows, path) -> None`
- Consumes: `read_csv`
**Test:** `python3 -m pytest tests/test_csv_writer.py`

Write one line per row.
Test cases: writing no rows and reading them back gives an empty list.

## Task 4: json reader

**Track:** b
**Model:** opus-medium
**Depends on:** Task 1
**Files:**
- Create: src/json_reader.py
- Test: tests/test_json.py
**Interfaces:**
- Produces: `read_json(path) -> list[Row]`
- Consumes: `parse`
**Test:** `python3 -m pytest tests/test_json.py`

json.load, then parse each item.
Test cases: a file holding an empty array returns an empty list.

## Task 5: cli

**Track:** integration
**Model:** opus-low
**Depends on:** Task 3, Task 4
**Files:**
- Create: src/cli.py
- Test: tests/test_cli.py
**Interfaces:**
- Produces: `main(argv) -> int`
- Consumes: `read_csv`, `read_json`, `write_csv`
**Test:** `python3 -m pytest tests/test_cli.py`

argparse with a subcommand per reader; write_csv at the end.
Test cases: no arguments returns 2.
