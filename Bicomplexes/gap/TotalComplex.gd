# SPDX-License-Identifier: GPL-2.0-or-later
# Bicomplexes: Bicomplexes for Abelian categories
#
# Declarations
#



DeclareAttribute( "TotalComplex", IsChainOrCochainBicomplex );
DeclareOperation( "TotalComplexFunctorial", [ IsChainOrCochainComplex, IsChainOrCochainBicomplexMorphism, IsChainOrCochainComplex ] );

#! @Description
#! Totalize the double complex obtained by applying a covariant biadditive
#! functor on a binary product to two cochain complexes. Both inputs must
#! have finite direct sums along the total diagonals, as required by TotalComplex.
#! @Arguments F
DeclareAttribute( "ExtendBiadditiveFunctorToComplexesByCochains", IsCapFunctor );
#! @Description
#! The chain version of ExtendBiadditiveFunctorToComplexesByCochains.
#! @Arguments F
DeclareAttribute( "ExtendBiadditiveFunctorToComplexesByChains", IsCapFunctor );

#! @Description
#! Totalize a biadditive functor contravariant in its first argument.
#! The differential on degree n maps is postcomposition with the target
#! differential minus (-1)^n times precomposition with the source differential.
#! @Arguments F
DeclareAttribute( "ExtendContravariantCovariantFunctorToComplexesByCochains", IsCapFunctor );

#! @Description
#! The ordered bidegrees and summands in degree n of a total complex C.
#! @Arguments C, n
DeclareOperation( "TotalComplexDiagonal", [ IsChainOrCochainComplex, IsInt ] );
