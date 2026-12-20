# SPDX-License-Identifier: GPL-2.0-or-later
# HomotopyCategories: Homotopy categories of additive categories
#
# Declarations
#


#! @Description
#! Extend an additive functor degreewise with its canonical suspension
#! comparison. The caller must ensure additivity.
#! @Arguments F
DeclareAttribute( "ExtendFunctorToHomotopyCategoriesByCochains", IsCapFunctor );
#! @Description
#! The corresponding degreewise extension for chain complexes.
#! @Arguments F
DeclareAttribute( "ExtendFunctorToHomotopyCategoriesByChains", IsCapFunctor );

DeclareAttribute( "LocalizationFunctorByProjectiveObjects", IsHomotopyCategory );
DeclareAttribute( "LocalizationFunctorByInjectiveObjects", IsHomotopyCategory );

#! @Description
#! Embed the underlying additive category as stalks in degree i.
#! @Arguments C, i
DeclareOperationWithCache( "StalkFunctor", [ IsHomotopyCategory, IsInt ] );

#! @Description
#! Take homology in degree i over an Abelian category.
#! @Arguments C, i
DeclareOperationWithCache( "HomologyFunctor", [ IsHomotopyCategoryByChains, IsInt ] );

#! @Description
#! Take cohomology in degree i over an Abelian category.
#! @Arguments C, i
DeclareOperationWithCache( "CohomologyFunctor", [ IsHomotopyCategoryByCochains, IsInt ] );

#! @Description
#! Restrict the stalk embedding to the full subcategory of complexes
#! whose specified bounds are contained in degree i. Its inverse
#! evaluates representatives in degree i, where homotopies vanish.
#! @Arguments K, i
DeclareOperationWithCache( "StalkEquivalence", [ IsHomotopyCategory, IsInt ] );
DeclareOperationWithCache( "InverseStalkEquivalence", [ IsHomotopyCategory, IsInt ] );

#! @Description
#! Return the degree reversal from the chain model to its cochain model.
#! Use ReinterpretationFunctor(K) for the inverse.
#! @Arguments K
DeclareAttribute( "EquivalenceToCochainCategory", IsHomotopyCategoryByChains );

#! @Description
#! Resolve stalks in degree zero and take comparison maps modulo homotopy.
#! Use only when the computed projective resolutions terminate.
#! @Arguments A
DeclareAttribute( "ProjectiveResolutionFunctor", IsCapCategory );

#! @Description
#! Dually, resolve stalks by injectives when the computed resolutions terminate.
#! @Arguments A
DeclareAttribute( "InjectiveResolutionFunctor", IsCapCategory );

#! @Description
#! Extend a covariant biadditive functor in two variables by totalization
#! on representatives. Load Bicomplexes and use complexes with finite
#! diagonals. This computes the ordinary total functor on homotopy classes.
#! @Arguments F
DeclareAttribute( "ExtendBiadditiveFunctorToHomotopyCategoriesByCochains", IsCapFunctor );
#! @Description
#! The corresponding extension for chain complexes.
#! @Arguments F
DeclareAttribute( "ExtendBiadditiveFunctorToHomotopyCategoriesByChains", IsCapFunctor );
