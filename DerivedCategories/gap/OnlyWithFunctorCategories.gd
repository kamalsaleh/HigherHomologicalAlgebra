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
