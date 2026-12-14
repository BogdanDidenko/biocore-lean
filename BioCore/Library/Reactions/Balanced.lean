module

public import BioCore.Library.Reactions.Chunk0001
public import BioCore.Library.Reactions.Chunk0002
public import BioCore.Library.Reactions.Chunk0003
public import BioCore.Library.Reactions.Chunk0004
public import BioCore.Library.Reactions.Chunk0005
public import BioCore.Library.Reactions.Chunk0006
public import BioCore.Library.Reactions.Chunk0007
public import BioCore.Library.Reactions.Chunk0008
public import BioCore.Library.Reactions.Chunk0009
public import BioCore.Library.Reactions.Chunk0010
public import BioCore.Library.Reactions.Chunk0011
public import BioCore.Library.Reactions.Chunk0012
public import BioCore.Library.Reactions.Chunk0013
public import BioCore.Library.Reactions.Chunk0014
public import BioCore.Library.Reactions.Chunk0015
public import BioCore.Library.Reactions.Chunk0016
public import BioCore.Library.Reactions.Chunk0017
public import BioCore.Library.Reactions.Chunk0018
public import BioCore.Library.Reactions.Chunk0019
public import BioCore.Library.Reactions.Chunk0020
public import BioCore.Library.Reactions.Chunk0021
public import BioCore.Library.Reactions.Chunk0022
public import BioCore.Library.Reactions.Chunk0023
public import BioCore.Library.Reactions.Chunk0024
public import BioCore.Library.Reactions.Chunk0025
public import BioCore.Library.Reactions.Chunk0026
public import BioCore.Library.Reactions.Chunk0027
public import BioCore.Library.Reactions.Chunk0028
public import BioCore.Library.Reactions.Chunk0029
public import BioCore.Library.Reactions.Chunk0030
public import BioCore.Library.Reactions.Chunk0031
public import BioCore.Library.Reactions.Chunk0032
public import BioCore.Library.Reactions.Chunk0033
public import BioCore.Library.Reactions.Chunk0034
public import BioCore.Library.Reactions.Chunk0035
public import BioCore.Library.Reactions.Chunk0036
public import BioCore.Library.Reactions.Chunk0037
public import BioCore.Library.Reactions.Chunk0038
public import BioCore.Library.Reactions.Chunk0039
public import BioCore.Library.Reactions.Chunk0040
public import BioCore.Library.Reactions.Chunk0041
public import BioCore.Library.Reactions.Chunk0042
public import BioCore.Library.Reactions.Chunk0043
public import BioCore.Library.Reactions.Chunk0044
public import BioCore.Library.Reactions.Chunk0045
public import BioCore.Library.Reactions.Chunk0046
public import BioCore.Library.Reactions.Chunk0047
public import BioCore.Library.Reactions.Chunk0048
public import BioCore.Library.Reactions.Chunk0049
public import BioCore.Library.Reactions.Chunk0050
public import BioCore.Library.Reactions.Chunk0051
public import BioCore.Library.Reactions.Chunk0052
public import BioCore.Library.Reactions.Chunk0053
public import BioCore.Library.Reactions.Chunk0054
public import BioCore.Library.Reactions.Chunk0055
public import BioCore.Library.Reactions.Chunk0056
public import BioCore.Library.Reactions.Chunk0057
public import BioCore.Library.Reactions.Chunk0058
public import BioCore.Library.Reactions.Chunk0059
public import BioCore.Library.Reactions.Chunk0060
public import BioCore.Library.Reactions.Chunk0061
public import BioCore.Library.Reactions.Chunk0062
public import BioCore.Library.Reactions.Chunk0063
public import BioCore.Library.Reactions.Basic
/-! GENERATED: every reaction of the library that has a `_isBalanced` theorem, as one list. -/

@[expose] public section

namespace BioCore.Rhea
open BioCore

def balancedLibrary : List FSum := balanced_Chunk0001 ++ (balanced_Chunk0002 ++ (balanced_Chunk0003 ++ (balanced_Chunk0004 ++ (balanced_Chunk0005 ++ (balanced_Chunk0006 ++ (balanced_Chunk0007 ++ (balanced_Chunk0008 ++ (balanced_Chunk0009 ++ (balanced_Chunk0010 ++ (balanced_Chunk0011 ++ (balanced_Chunk0012 ++ (balanced_Chunk0013 ++ (balanced_Chunk0014 ++ (balanced_Chunk0015 ++ (balanced_Chunk0016 ++ (balanced_Chunk0017 ++ (balanced_Chunk0018 ++ (balanced_Chunk0019 ++ (balanced_Chunk0020 ++ (balanced_Chunk0021 ++ (balanced_Chunk0022 ++ (balanced_Chunk0023 ++ (balanced_Chunk0024 ++ (balanced_Chunk0025 ++ (balanced_Chunk0026 ++ (balanced_Chunk0027 ++ (balanced_Chunk0028 ++ (balanced_Chunk0029 ++ (balanced_Chunk0030 ++ (balanced_Chunk0031 ++ (balanced_Chunk0032 ++ (balanced_Chunk0033 ++ (balanced_Chunk0034 ++ (balanced_Chunk0035 ++ (balanced_Chunk0036 ++ (balanced_Chunk0037 ++ (balanced_Chunk0038 ++ (balanced_Chunk0039 ++ (balanced_Chunk0040 ++ (balanced_Chunk0041 ++ (balanced_Chunk0042 ++ (balanced_Chunk0043 ++ (balanced_Chunk0044 ++ (balanced_Chunk0045 ++ (balanced_Chunk0046 ++ (balanced_Chunk0047 ++ (balanced_Chunk0048 ++ (balanced_Chunk0049 ++ (balanced_Chunk0050 ++ (balanced_Chunk0051 ++ (balanced_Chunk0052 ++ (balanced_Chunk0053 ++ (balanced_Chunk0054 ++ (balanced_Chunk0055 ++ (balanced_Chunk0056 ++ (balanced_Chunk0057 ++ (balanced_Chunk0058 ++ (balanced_Chunk0059 ++ (balanced_Chunk0060 ++ (balanced_Chunk0061 ++ (balanced_Chunk0062 ++ (balanced_Chunk0063 ++ ([])))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))

/-- Every member of `balancedLibrary` is balanced (assembled from the per-reaction theorems). -/
theorem balancedLibrary_all : ∀ r ∈ balancedLibrary, FSum.IsBalanced r := bal_append balanced_Chunk0001_all (bal_append balanced_Chunk0002_all (bal_append balanced_Chunk0003_all (bal_append balanced_Chunk0004_all (bal_append balanced_Chunk0005_all (bal_append balanced_Chunk0006_all (bal_append balanced_Chunk0007_all (bal_append balanced_Chunk0008_all (bal_append balanced_Chunk0009_all (bal_append balanced_Chunk0010_all (bal_append balanced_Chunk0011_all (bal_append balanced_Chunk0012_all (bal_append balanced_Chunk0013_all (bal_append balanced_Chunk0014_all (bal_append balanced_Chunk0015_all (bal_append balanced_Chunk0016_all (bal_append balanced_Chunk0017_all (bal_append balanced_Chunk0018_all (bal_append balanced_Chunk0019_all (bal_append balanced_Chunk0020_all (bal_append balanced_Chunk0021_all (bal_append balanced_Chunk0022_all (bal_append balanced_Chunk0023_all (bal_append balanced_Chunk0024_all (bal_append balanced_Chunk0025_all (bal_append balanced_Chunk0026_all (bal_append balanced_Chunk0027_all (bal_append balanced_Chunk0028_all (bal_append balanced_Chunk0029_all (bal_append balanced_Chunk0030_all (bal_append balanced_Chunk0031_all (bal_append balanced_Chunk0032_all (bal_append balanced_Chunk0033_all (bal_append balanced_Chunk0034_all (bal_append balanced_Chunk0035_all (bal_append balanced_Chunk0036_all (bal_append balanced_Chunk0037_all (bal_append balanced_Chunk0038_all (bal_append balanced_Chunk0039_all (bal_append balanced_Chunk0040_all (bal_append balanced_Chunk0041_all (bal_append balanced_Chunk0042_all (bal_append balanced_Chunk0043_all (bal_append balanced_Chunk0044_all (bal_append balanced_Chunk0045_all (bal_append balanced_Chunk0046_all (bal_append balanced_Chunk0047_all (bal_append balanced_Chunk0048_all (bal_append balanced_Chunk0049_all (bal_append balanced_Chunk0050_all (bal_append balanced_Chunk0051_all (bal_append balanced_Chunk0052_all (bal_append balanced_Chunk0053_all (bal_append balanced_Chunk0054_all (bal_append balanced_Chunk0055_all (bal_append balanced_Chunk0056_all (bal_append balanced_Chunk0057_all (bal_append balanced_Chunk0058_all (bal_append balanced_Chunk0059_all (bal_append balanced_Chunk0060_all (bal_append balanced_Chunk0061_all (bal_append balanced_Chunk0062_all (bal_append balanced_Chunk0063_all (bal_nil)))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))

end BioCore.Rhea
