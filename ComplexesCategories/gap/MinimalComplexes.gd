# SPDX-License-Identifier: GPL-2.0-or-later
#! @Chapter Constructors
#! @Section Minimal complexes

#! @Description
#! For a bounded complex, decide whether all differentials are in the
#! categorical radical. This tests the given representative.
#! @Arguments C
DeclareProperty( "IsMinimalComplex", IsChainOrCochainComplex );

#! @Description
#! Split a bounded complex C as a minimal complex M and a sum D of
#! two-term identity complexes. Return [[i_M,i_D],[p_M,p_D],h] with
#! strict inclusions and projections and a degree-reversing homotopy
#! on C satisfying $dh+hd=1_C-i_M p_M=i_D p_D$.
#! Return fail for infinite bounds or unavailable decompositions.
#! The algorithm uses Krull-Schmidt decompositions of terms, never of C.
#! @Arguments C
DeclareAttribute( "MinimalComplexDecompositionOrFail", IsChainOrCochainComplex );

#! @Description
#! The minimal summand, or fail when the splitting cannot be computed.
#! @Arguments C
DeclareAttribute( "MinimalComplexOrFail", IsChainOrCochainComplex );

#! @Description
#! The minimal summand of C. Requires a successful splitting.
#! @Arguments C
DeclareAttribute( "MinimalComplex", IsChainOrCochainComplex );

#! @Description
#! The complementary contractible complex. Requires a successful splitting.
#! @Arguments C
DeclareAttribute( "ContractibleSummand", IsChainOrCochainComplex );
