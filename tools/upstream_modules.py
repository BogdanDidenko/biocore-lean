"""List changes between two atlas-lean commits in the areas BioCore draws on.

Usage: python3 tools/upstream_modules.py OLD NEW   (run inside a git checkout of atlas-lean)
Not trusted: it only prepares the review of a pin bump.
"""
import subprocess
import sys

AREAS = ["PhyslibExt/Chemistry/", "PhyslibExt/Thermodynamics/", "Domains/Chemistry/",
         "Domains/Biology/Dynamics/", "MathlibExt/LinearAlgebra/", "MathlibExt/Analysis/Convex/"]
ALLOWLIST = ["PhyslibExt/Chemistry/Stoichiometry/Balance.lean",
             "MathlibExt/Analysis/Convex/LinearProgrammingDuality.lean",
             "MathlibExt/Analysis/Convex/LinearProgrammingWeakDuality.lean",
             "Domains/Biology/Dynamics/LooplessFluxNotContainsLoopIffCertificates.lean",
             "Domains/Biology/Dynamics/ThermodynamicallyFeasibleFlux.lean",
             "PhyslibExt/Chemistry/Thermodynamics/Thermochemistry.lean"]


def git(*args):
    return subprocess.run(["git", *args], check=True, capture_output=True, text=True).stdout


def main(old, new):
    out = git("diff", "--name-status", "-M", old, new, "--", *AREAS)
    for line in out.splitlines():
        if line.endswith(".lean"):
            print(line)
    present = set(git("ls-tree", "-r", "--name-only", new).splitlines())
    for path in ALLOWLIST:
        print(("ok      " if path in present else "MISSING ") + path)


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
