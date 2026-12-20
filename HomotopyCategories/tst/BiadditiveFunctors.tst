# SPDX-License-Identifier: GPL-2.0-or-later
gap> START_TEST( "BiadditiveHomotopyFunctors" );
gap> LoadPackage( "Bicomplexes", false );;
gap> LoadPackage( "HomotopyCategories", false );;
gap> ReadPackage( "Bicomplexes", "examples/TensorProduct.g" );;
gap> for extend in [ ExtendBiadditiveFunctorToHomotopyCategoriesByCochains, ExtendBiadditiveFunctorToHomotopyCategoriesByChains ] do
>     m := TensorOfIdentities( extend( F ) );
>     Assert( 0, IsZeroForMorphisms( m ) );
> od;
gap> STOP_TEST( "BiadditiveHomotopyFunctors", 1 );
