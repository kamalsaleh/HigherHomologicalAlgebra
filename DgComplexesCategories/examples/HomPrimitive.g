# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section A primitive in the second variable
#! Postcomposition carries the primitive to a homotopy of row complexes.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
names := [ "X", "Y", "Z" ];;
arrows := [ [ "a", [ "X", "Y" ], 0 ], [ "b", [ "Y", "Z" ], 0 ],
            [ "h", [ "X", "Z" ], -1 ] ];;
rels := [ [ "d", "a", [] ], [ "d", "b", [] ],
          [ "d", "h", [ [ 1, [ "a", "b" ] ] ] ] ];;
P := PresentedDgCategory( names, arrows, rels );;
C := RangeOfFunctor( DgRealizationFunctor( P ) );;
a := DgGenerator( C, "a" );; b := DgGenerator( C, "b" );;
h := DgGenerator( C, "h" );;
M := DiagonalDgBimodule( C );;
H := DgHomBifunctor( C );;
IsIdenticalObj( SourceOfFunctor( H ), DgEnvelopingCategory( C ) ) and IsIdenticalObj( ObjectDatum( M ), H );
#! true
i := IdentityMorphism( Source( a ) );;
u := DgBimoduleAt( M, i, h );;
w := PreCompose( DgBimoduleAt( M, i, a ), DgBimoduleAt( M, i, b ) );;
DifferentialOfMorphism( u ) = w and not IsZeroForMorphisms( w );
#! true
Source( u ) = DgBimoduleAt( M, Source( a ), Source( a ) ) and Range( u ) = DgBimoduleAt( M, Source( a ), Range( b ) );
#! true
IsZeroForObjects( DgBimoduleAt( M, Range( b ), Source( a ) ) );
#! true
IsZeroForMorphisms( DgBimoduleAt( M, i, ZeroMorphism( Range( b ), Source( a ) ) ) );
#! true
j := IdentityMorphism( Range( b ) );;
p := DgBimoduleAt( M, h, j );;
Source( p ) = DgBimoduleAt( M, Range( b ), Range( b ) ) and Range( p ) = Range( u );
#! true
DifferentialOfMorphism( p ) = PreCompose( DgBimoduleAt( M, b, j ), DgBimoduleAt( M, a, j ) );
#! true
#! @EndExample
