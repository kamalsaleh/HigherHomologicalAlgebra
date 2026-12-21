# SPDX-License-Identifier: GPL-2.0-or-later
# DgComplexesCategories: Category of graded (co)chain complexes of an additive category
#
# Reading the declaration part of the package.
#
ReadPackage( "DgComplexesCategories", "gap/Categories.gd" );
ReadPackage( "DgComplexesCategories", "gap/Complexes.gd" );
ReadPackage( "DgComplexesCategories", "gap/ChainMaps.gd" );
ReadPackage( "DgComplexesCategories", "gap/HomStructure.gd" );

#if IsPackageMarkedForLoading( "Algebroids", ">= 2022.09.23" ) then
#    ReadPackage( "DgComplexesCategories", "gap/DgComplexesOfAdditiveClosureOfAlgebroid.gd" );
#fi;

ReadPackage( "DgComplexesCategories", "gap/Comparisons.gd" );
ReadPackage( "DgComplexesCategories", "gap/FiniteDgCategories.gd" );
ReadPackage( "DgComplexesCategories", "gap/Formality.gd" );
ReadPackage( "DgComplexesCategories", "gap/GeneratedDgCategories.gd" );
ReadPackage( "DgComplexesCategories", "gap/DgRealizations.gd" );
ReadPackage( "DgComplexesCategories", "gap/DgFunctors.gd" );
ReadPackage( "DgComplexesCategories", "gap/MinimalDgRealizations.gd" );
ReadPackage( "DgComplexesCategories", "gap/DgNaturalTransformations.gd" );
ReadPackage( "DgComplexesCategories", "gap/Total.gd" );
ReadPackage( "DgComplexesCategories", "gap/TotalFunctors.gd" );
ReadPackage( "DgComplexesCategories", "gap/Presented.gd" );
ReadPackage( "DgComplexesCategories", "gap/Modules.gd" );
ReadPackage( "DgComplexesCategories", "gap/Bimodules.gd" );
ReadPackage( "DgComplexesCategories", "gap/Bar.gd" );
ReadPackage( "DgComplexesCategories", "gap/Gerstenhaber.gd" );
ReadPackage( "DgComplexesCategories", "gap/Morita.gd" );
ReadPackage( "DgComplexesCategories", "gap/Tilting.gd" );
ReadPackage( "DgComplexesCategories", "gap/QuasiEquivalences.gd" );
