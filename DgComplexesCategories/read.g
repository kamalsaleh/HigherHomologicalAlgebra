# SPDX-License-Identifier: GPL-2.0-or-later
# DgComplexesCategories: Category of graded (co)chain complexes of an additive category
#
# Reading the implementation part of the package.
#
ReadPackage( "DgComplexesCategories", "gap/Categories.gi" );
ReadPackage( "DgComplexesCategories", "gap/Complexes.gi" );
ReadPackage( "DgComplexesCategories", "gap/ChainMaps.gi" );
ReadPackage( "DgComplexesCategories", "gap/HomStructure.gi" );

#if IsPackageMarkedForLoading( "Algebroids", ">= 2022.09.23" ) then
#    ReadPackage( "DgComplexesCategories", "gap/precompiled_categories/CategoryOfDgComplexesOfAdditiveClosureOfAlgebroidPrecompiled.gi" );
#    ReadPackage( "DgComplexesCategories", "gap/DgComplexesOfAdditiveClosureOfAlgebroid.gi" );
#fi;
ReadPackage( "DgComplexesCategories", "gap/Comparisons.gi" );
ReadPackage( "DgComplexesCategories", "gap/FiniteDgCategories.gi" );
ReadPackage( "DgComplexesCategories", "gap/Formality.gi" );
ReadPackage( "DgComplexesCategories", "gap/GeneratedDgCategories.gi" );
ReadPackage( "DgComplexesCategories", "gap/DesignDgComplexesCategory.gi" );
ReadPackage( "DgComplexesCategories", "gap/DgRealizations.gi" );
ReadPackage( "DgComplexesCategories", "gap/DgFunctors.gi" );
ReadPackage( "DgComplexesCategories", "gap/MinimalDgRealizations.gi" );
ReadPackage( "DgComplexesCategories", "gap/DgNaturalTransformations.gi" );
ReadPackage( "DgComplexesCategories", "gap/TotalHom.gi" );
ReadPackage( "DgComplexesCategories", "gap/Total.gi" );
ReadPackage( "DgComplexesCategories", "gap/TotalFunctors.gi" );
ReadPackage( "DgComplexesCategories", "gap/Presented.gi" );
ReadPackage( "DgComplexesCategories", "gap/Modules.gi" );
ReadPackage( "DgComplexesCategories", "gap/Bimodules.gi" );
ReadPackage( "DgComplexesCategories", "gap/Bar.gi" );
ReadPackage( "DgComplexesCategories", "gap/Gerstenhaber.gi" );
ReadPackage( "DgComplexesCategories", "gap/Morita.gi" );
ReadPackage( "DgComplexesCategories", "gap/Tilting.gi" );
ReadPackage( "DgComplexesCategories", "gap/QuasiEquivalences.gi" );
