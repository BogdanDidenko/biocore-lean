"""List changes between two atlas-lean commits in the areas BioCore draws on.

Usage: python3 tools/upstream_modules.py OLD NEW   (run inside a git checkout of atlas-lean)
Not trusted: it only prepares the review of a pin bump.
"""
import subprocess
import sys

# Since commit 5bb0413 the libraries of atlas-lean live under `library/`.
PREFIX = "library/"
AREAS = [PREFIX + a for a in ["PhyslibExt/Chemistry/", "PhyslibExt/Thermodynamics/", "Domains/Chemistry/",
         "Domains/Biology/Dynamics/", "MathlibExt/LinearAlgebra/", "MathlibExt/Analysis/Convex/"]]
ALLOWLIST = ["PhyslibExt/Chemistry/Stoichiometry/Balance.lean",
             "MathlibExt/Analysis/Convex/LinearProgrammingDuality.lean",
             "MathlibExt/Analysis/Convex/LinearProgrammingWeakDuality.lean",
             "Domains/Biology/Dynamics/LooplessFluxNotContainsLoopIffCertificates.lean",
             "Domains/Biology/Dynamics/ThermodynamicallyFeasibleFlux.lean",
             "PhyslibExt/Chemistry/Thermodynamics/Thermochemistry.lean",
             "Domains/Chemistry/ProcessBalances/OpenElementalBalance.lean"]


def git(*args):
    return subprocess.run(["git", *args], check=True, capture_output=True, text=True).stdout


def main(old, new):
    out = git("diff", "--name-status", "-M", old, new, "--", *AREAS)
    for line in out.splitlines():
        if line.endswith(".lean"):
            print(line)
    present = set(git("ls-tree", "-r", "--name-only", new).splitlines())
    for path in ALLOWLIST:
        print(("ok      " if PREFIX + path in present else "MISSING ") + path)


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
