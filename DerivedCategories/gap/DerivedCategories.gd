# SPDX-License-Identifier: GPL-2.0-or-later
# DerivedCategories: Derived categories of Abelian categories
#
# Declarations
#
DeclareCategory( "IsDerivedCategory", IsCapCategory );

DeclareCategory( "IsDerivedCategoryByCochains", IsDerivedCategory );
DeclareCategory( "IsDerivedCategoryByChains", IsDerivedCategory );


DeclareAttribute( "DerivedCategoryByCochains", IsCapCategory );
DeclareAttribute( "DerivedCategoryByChains", IsCapCategory );

DeclareAttribute( "DefiningCategory", IsDerivedCategory );

DeclareGlobalFunction( "ADD_EXTRA_FUNCTIONS_TO_DERIVED_CATEGORY_VIA_LOCALIZATION_BY_PROJECTIVE_OBJECTS" );
DeclareGlobalFunction( "INSTALL_DERIVED_TRIANGLES" );
DeclareGlobalFunction( "INSTALL_DERIVED_FINITE_HOM" );
DeclareGlobalFunction( "INSTALL_DERIVED_IDEMPOTENT_SPLITTING" );

#! @Description
#! Full triangulated subcategory of certified perfect objects of the
#! bounded derived category of C. Use PerfectObjectOrFail to enter it.
DeclareAttribute( "PerfectDerivedCategory", IsCapCategory );
DeclareAttribute( "PerfectDerivedEquivalence", IsCapCategory );
DeclareAttribute( "InversePerfectDerivedEquivalence", IsCapCategory );
DeclareAttribute( "UnitOfPerfectDerivedEquivalence", IsCapCategory );
DeclareAttribute( "CounitOfPerfectDerivedEquivalence", IsCapCategory );
