# SPDX-License-Identifier: GPL-2.0-or-later
gap> START_TEST( "BiadditiveFunctors" );
gap> LoadPackage( "Bicomplexes", false );;
gap> ReadPackage( "Bicomplexes", "examples/TensorProduct.g" );;
gap> for extend in [ ExtendBiadditiveFunctorToComplexesByCochains, ExtendBiadditiveFunctorToComplexesByChains ] do
>     m := TensorOfIdentities( extend( F ) );
>     Assert( 0, not IsZeroForMorphisms( m ) );
> od;
gap> STOP_TEST( "BiadditiveFunctors", 1 );
