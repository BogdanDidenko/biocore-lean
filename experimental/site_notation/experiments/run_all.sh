#!/bin/sh
# Every experiment into the folder given. Needs numpy, scipy, gemmi, codac, z3-solver, cvxpy, clarabel, g++ and the network (RCSB).
set -e
cd "$(dirname "$0")"; out="${1:-raw}"; mkdir -p "$out"; export ICP_BUILD="${ICP_BUILD:-/tmp}"
python3 e0_ranges.py > "$out/e0.json"; python3 e9_one_atom.py > "$out/e9.json"; python3 e4_shape.py > "$out/e4.json"
python3 e5_e6_e7_sites.py > "$out/e5_e6_e7.json"; python3 e8_e10.py > "$out/e8_e10.json"
python3 e11_rest.py > "$out/e11.json"; python3 second_look.py > "$out/second_look.json"
[ "$2" = short ] || { python3 e3_chains.py > "$out/e3.json"; python3 e1_e2_solver.py 300 > "$out/e1_e2.json"; }
