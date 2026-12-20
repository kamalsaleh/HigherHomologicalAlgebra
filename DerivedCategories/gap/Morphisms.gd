# SPDX-License-Identifier: GPL-2.0-or-later
# DerivedCategories: Derived categories of Abelian categories
#
# Declarations
#


DeclareCategory( "IsDerivedCategoryMorphism", IsCapCategoryMorphism );

DeclareCategory( "IsDerivedCategoryByCochainsMorphism", IsDerivedCategoryMorphism );
DeclareCategory( "IsDerivedCategoryByChainsMorphism", IsDerivedCategoryMorphism );

DeclareAttribute( "DefiningPairOfMorphisms", IsCapCategoryMorphism );

#! @Description
#! For a bounded cochain map in the homotopy category return a
#! quasi-isomorphism into its source making the composite null-homotopic,
#! or fail if no witness was found. Failure does not certify nonvanishing.
DeclareOperation( "QuasiIsomorphismMakingMorphismZeroUpToHomotopyOrFail", [ IsHomotopyCategoryByCochainsMorphism ] );
DeclareGlobalFunction( "DERIVED_ZERO_WITNESS" );
DeclareOperation( "DERIVED_FINITE_AUGMENTATION", [ IsHomotopyCategoryByCochainsObject, IsInt ] );
