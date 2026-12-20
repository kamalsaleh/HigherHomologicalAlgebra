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

#! @Description
#! On bounded complexes over the additive closure of the admissible
#! source of C, extend Yoneda degreewise and localize into per(C).
#! The inverse uses projective covers to recover matrices. For a general
#! algebroid one may first need the idempotent completion.
DeclareAttribute( "PerfectYonedaEquivalence", IsPreSheafCategory );
DeclareAttribute( "InversePerfectYonedaEquivalence", IsPreSheafCategory );
DeclareAttribute( "UnitOfPerfectYonedaEquivalence", IsPreSheafCategory );
DeclareAttribute( "CounitOfPerfectYonedaEquivalence", IsPreSheafCategory );

#! @Description
#! Construct the triangle in the additive model, using transport
#! when direct Nakayama construction is unavailable. The second argument is a bounded
#! complex in the source of PerfectYonedaEquivalence(C).
DeclareOperation( "PerfectYonedaTriangleEndingInOrFail", [ IsPreSheafCategory, IsHomotopyCategoryObject ] );
DeclareOperation( "PerfectYonedaTriangleStartingInOrFail", [ IsPreSheafCategory, IsHomotopyCategoryObject ] );
DeclareOperation( "PerfectYonedaAuslanderReitenComponent", [ IsPreSheafCategory, IsHomotopyCategoryObject, IsInt ] );

#! @Description
#! Nakayama and its inverse on bounded complexes of formal sums.
#! Return fail unless the source is certified admissible and finite
#! global dimension or self-injectivity has been verified.
DeclareAttribute( "MatrixNakayamaFunctorOrFail", IsPreSheafCategory );
DeclareAttribute( "InverseMatrixNakayamaFunctorOrFail", IsPreSheafCategory );
#! @Description
#! Return a nonzero map from X to a simplified representative of its
#! Nakayama image, or dually from its simplified inverse image to X.
#! Return fail if the required functor or indecomposability is uncertified.
DeclareOperation( "MatrixAlmostVanishingMorphismOrFail", [ IsPreSheafCategory, IsHomotopyCategoryObject ] );
DeclareOperation( "InverseMatrixAlmostVanishingMorphismOrFail", [ IsPreSheafCategory, IsHomotopyCategoryObject ] );
