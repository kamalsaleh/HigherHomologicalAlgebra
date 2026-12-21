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
#! The normalized bar resolution, with homological degree n in
#! cochain degree -n, in the additive closure of the enveloping
#! algebroid. Requires a nonempty split directed data-table algebroid.
DeclareAttribute( "TensorBarResolutionOrFail", IsFpAlgebroidFromDataTables );
DeclareAttribute( "AugmentedTensorBarComplexOrFail", IsFpAlgebroidFromDataTables );
DeclareAttribute( "AugmentedMinimalTensorBarComplexOrFail", IsFpAlgebroidFromDataTables );
#! @Description
#! The raw and minimal fields each contain two mutually inverse chain
#! maps. The first map goes from the generic realization to the tensor
#! construction. Return fail if a comparison cannot be certified.
DeclareAttribute( "TensorBarComparisonOrFail", IsFpAlgebroidFromDataTables );

#! @Description
#! Normalized Hochschild cochains with diagonal coefficients for the
#! split directed algebroids supported by TensorBarResolutionOrFail.
DeclareAttribute( "HochschildCochainComplexOrFail", IsFpAlgebroidFromDataTables );
#! @Description
#! Return the degree n cohomology object in the range of the hom structure.
DeclareOperation( "HochschildCohomologyOrFail", [ IsFpAlgebroidFromDataTables, IsInt ] );
#! @Description
#! Return the map from the tensor product of the degree p and q
#! cohomology objects to degree p+q, in prefix then suffix order.
DeclareOperation( "HochschildCupProductOrFail", [ IsFpAlgebroidFromDataTables, IsInt, IsInt ] );
#! @Description
#! The Gerstenhaber bracket from the tensor product of degrees p and q
#! to degree p+q-1. In degree one the first derivation acts on the
#! output of the second, minus the reverse composition.
DeclareOperation( "GerstenhaberBracketOrFail", [ IsFpAlgebroidFromDataTables, IsInt, IsInt ] );

#! @Description
#! Lift a map into degree n cohomology to normalized cochains. Rows
#! can represent several classes at once. The lift need not be canonical.
DeclareOperation( "HochschildCocycleRepresentativeOrFail", [ IsFpAlgebroidFromDataTables, IsInt, IsCapCategoryMorphism ] );
#! @Description
#! Project a map into degree n cochains to cohomology, returning fail
#! if its image is not contained in the cocycles.
DeclareOperation( "HochschildCohomologyClassOrFail", [ IsFpAlgebroidFromDataTables, IsInt, IsCapCategoryMorphism ] );
#! @Description
#! Native GAP Lie algebra of outer derivations in the ordered row
#! basis of degree one, over internal finite fields or the rationals.
DeclareAttribute( "HochschildCohomologyLieAlgebraOrFail", IsFpAlgebroidFromDataTables );
#! @Description
#! Native GAP left module on degree n cohomology for the preceding
#! Lie algebra. The action is the degree (1,n) Gerstenhaber bracket.
DeclareOperation( "HochschildCohomologyModuleOrFail", [ IsFpAlgebroidFromDataTables, IsInt ] );

#! @Description
#! For a map into HH^2 return the lifted cochain, normalized pairs,
#! constant products and their linear corrections in the same order.
DeclareOperation( "InfinitesimalDeformationOrFail", [ IsFpAlgebroidFromDataTables, IsCapCategoryMorphism ] );
#! @Description
#! Given a single class from the tensor unit into HH^2, return
#! the obstruction in HH^3 to extending through second order.
DeclareOperation( "SecondOrderDeformationObstructionOrFail", [ IsFpAlgebroidFromDataTables, IsCapCategoryMorphism ] );
#! @Description
#! For a single class construct the data-table algebroid with the
#! lifted linear correction added to multiplication. Return fail
#! if that product requires higher corrections to be associative.
DeclareOperation( "LinearDeformationAlgebroidOrFail", [ IsFpAlgebroidFromDataTables, IsCapCategoryMorphism ] );

#! @Description
#! Restrict normalized cochains along a fully faithful linear functor
#! between split directed data-table algebroids with a common Hom range.
DeclareAttribute( "HochschildRestrictionOrFail", IsCapFunctor );
#! @Description
#! For two full embeddings into the same algebroid, return the two
#! restriction quasi-isomorphisms and induced maps from the first
#! source to the second, indexed by degree plus one. Return fail
#! if either restriction is not a quasi-isomorphism.
DeclareOperation( "HochschildComparisonOrFail", [ IsCapFunctor, IsCapFunctor ] );
#! @Description
#! Compare A with the endomorphism algebroid of a left mutation of
#! its ordered projective stalks. Requires a tilting module and a
#! common directed full subcategory giving two restriction
#! quasi-isomorphisms. The result includes mutation, target, ambient,
#! embeddings, left, right and maps in degrees starting at zero.
DeclareOperation( "HochschildComparisonForLeftTiltingMutationOrFail",
    [ IsFpAlgebroidFromDataTables, IsPosInt ] );

#! @Description
#! For full embeddings F and G into C, keep disjoint copies of their
#! sources and the cross Homs from F to G. Compute the comparison
#! through this triangular category and the cochain map from C.
#! Return fail if the two triangular restrictions are not quasi-isomorphisms.
DeclareOperation( "HochschildTriangularComparisonOrFail", [ IsCapFunctor, IsCapFunctor ] );
