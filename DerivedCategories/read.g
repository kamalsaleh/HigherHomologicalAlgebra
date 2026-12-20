# SPDX-License-Identifier: GPL-2.0-or-later
# DerivedCategories: Derived categories of Abelian categories
#
# Reading the implementation part of the package.
#
ReadPackage( "DerivedCategories", "gap/DerivedCategories.gi" );
ReadPackage( "DerivedCategories", "gap/Objects.gi" );
ReadPackage( "DerivedCategories", "gap/Morphisms.gi" );
ReadPackage( "DerivedCategories", "gap/Functors.gi" );
ReadPackage( "DerivedCategories", "gap/HomStructure.gi" );
ReadPackage( "DerivedCategories", "gap/IdempotentSplitting.gi" );
ReadPackage( "DerivedCategories", "gap/Perfect.gi" );
ReadPackage( "DerivedCategories", "gap/TriangulatedStructure.gi" );

#= comment for Julia
if IsPackageMarkedForLoading( "FunctorCategories", ">= 2022.09.23" ) then
# =#

ReadPackage( "DerivedCategories", "gap/OnlyWithFunctorCategories.gi" );
ReadPackage( "DerivedCategories", "gap/TensorBar.gi" );
ReadPackage( "DerivedCategories", "gap/Hochschild.gi" );
ReadPackage( "DerivedCategories", "gap/AuslanderReiten.gi" );

#= comment for Julia
fi;
# =#
