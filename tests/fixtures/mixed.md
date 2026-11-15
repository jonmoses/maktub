# Fixture mixed

**Branch:** fixture-mixed

## Tracks
| Track | Tasks | Runs |
|---|---|---|
| foundation | 1 | first, alone |
| c | | in parallel |
| a | 3 | in parallel |


## Task 1: one

**Track:** foundation
**Depends on:** Task 3
**Files:**
- Create: src/one.py
**Interfaces:**
- Produces: `one()`
- Consumes: none

## Task 3: three

**Track:** zzz
**Depends on:** Task 7
**Files:**
- Create: src/three.py
