# SPDX-License-Identifier: GPL-2.0-or-later
# DerivedCategories: Derived categories of Abelian categories
#
# Declarations
#


DeclareAttribute( "LocalizationFunctor", IsHomotopyCategory );
DeclareAttribute( "UniversalFunctorFromDerivedCategory", IsCapFunctor );

#! @Description
#! Embed the underlying additive category as stalks in degree i.
#! @Arguments C, i
DeclareOperationWithCache( "StalkFunctor", [ IsDerivedCategoryByCochains, IsInt ] );

#! @Description
#! Take cohomology in degree i over an Abelian category.
#! @Arguments C, i
DeclareOperationWithCache( "CohomologyFunctor", [ IsDerivedCategoryByCochains, IsInt ] );

#! @Description
#! Descend the degreewise extension of an exact additive functor to roofs.
#! The caller must ensure exactness, so that quasi-isomorphisms are preserved.
#! @Arguments F
DeclareAttribute( "ExtendExactFunctorToDerivedCategoriesByCochains", IsCapFunctor );
