# SPDX-License-Identifier: GPL-2.0-or-later
# DerivedCategories: Derived categories of Abelian categories
#
# Declarations
#
DeclareCategory( "IsDerivedCategory", IsCapCategory );

DeclareCategory( "IsDerivedCategoryByCochains", IsDerivedCategory );
DeclareCategory( "IsDerivedCategoryByChains", IsDerivedCategory );

#! @Chapter Getting started
#! @Section The cochain derived category

#! @Description
#!  For an abelian category <A>A</A>, construct its cochain derived category
#!  $D(A)$. Use <C>StalkFunctor( D, 0 )</C> to place objects of <A>A</A>
#!  in degree zero and <C>CohomologyFunctor( D, i )</C> to take cohomology
#!  in degree $i$. For a stalk in degree zero these functors recover the
#!  original object in degree zero and give zero in every other degree.
#! @Arguments A
#! @Returns a CAP category
DeclareAttribute( "DerivedCategoryByCochains", IsCapCategory );
DeclareAttribute( "DerivedCategoryByChains", IsCapCategory );

DeclareAttribute( "DefiningCategory", IsDerivedCategory );

DeclareGlobalFunction( "ADD_EXTRA_FUNCTIONS_TO_DERIVED_CATEGORY_VIA_LOCALIZATION_BY_PROJECTIVE_OBJECTS" );
