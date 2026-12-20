# SPDX-License-Identifier: GPL-2.0-or-later
# DerivedCategories: Derived categories of Abelian categories
#
# Declarations
#

DeclareCategory( "IsDerivedCategoryObject", IsCapCategoryObject );

DeclareCategory( "IsDerivedCategoryByCochainsObject", IsDerivedCategoryObject );
DeclareCategory( "IsDerivedCategoryByChainsObject", IsDerivedCategoryObject );

DeclareAttribute( "PerfectAugmentation", IsDerivedCategoryObject );
DeclareOperation( "PerfectObjectOrFail", [ IsDerivedCategoryByCochainsObject, IsPosInt ] );
DeclareOperation( "MinimalProjectiveRepresentativeOrFail", [ IsDerivedCategoryByCochainsObject, IsPosInt ] );
