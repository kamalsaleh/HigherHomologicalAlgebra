# SPDX-License-Identifier: GPL-2.0-or-later
# DerivedCategories: Derived categories of Abelian categories
#
# Declarations
#

DeclareAttribute( "TensorProductFunctorOfStrongExceptionalSequence", IsCapFullSubcategory );
DeclareAttribute( "HomFunctorOfStrongExceptionalSequence", IsCapFullSubcategory );
DeclareAttribute( "UnitOfTensorHomAdjunction", IsCapFullSubcategory );
DeclareAttribute( "CounitOfTensorHomAdjunction", IsCapFullSubcategory );

DeclareAttribute( "EmbeddingIntoDerivedCategory", IsHomotopyCategory );
DeclareAttribute( "EquivalenceOntoDerivedCategory", IsHomotopyCategory );

#! @Description
#! Unit and counit for the derived adjunction between presheaves on
#! the abstraction algebroid and the ambient category of the sequence.
#! Requires the terminating resolutions of UnitOfDerivedAdjunctionByCochains.
#! @Arguments seq
DeclareAttribute( "UnitOfDerivedTensorHomAdjunction", IsCapFullSubcategory );
DeclareAttribute( "CounitOfDerivedTensorHomAdjunction", IsCapFullSubcategory );

#! @Description
#! Send projective presheaves to sums of terms of the exceptional sequence
#! via the equivalence with the additive closure of its abstraction algebroid.
#! @Arguments seq
DeclareAttribute( "ExceptionalSequenceFunctorOnProjectives", IsCapFullSubcategory );
#! @Description
#! Image of a projective presentation of F under the functor on projectives.
#! Its cokernel computes the ordinary tensor product with the sequence.
#! @Arguments seq, F
DeclareOperationWithCache( "ExceptionalPresentationOfPreSheaf", [ IsCapFullSubcategory, IsCapCategoryObject ] );
