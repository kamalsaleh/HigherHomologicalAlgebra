# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section A composite with a chosen primitive
#! Remove the generator $h$ while keeping the same ambient complexes. The class of $ab$ then survives in degree zero. Finally generate from $h$ alone.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
vertices := [ [ "X", [ 0, 0 ] ], [ "Y", [ 0, 0 ] ], [ "Z", [ -1, 0 ] ] ];;
arrows := [ [ "a", [ "X", "Y" ], 0, fail ],
            [ "b", [ "Y", "Z" ], 0, fail ],
            [ "h", [ "X", "Z" ], -1, fail ] ];;
rels := [ [ "d", "a", [] ], [ "d", "b", [] ],
          [ "d", "h", [ [ 1, [ "a", "b" ] ] ] ] ];;
S := DgCochainComplexCategoryFromGeneratorsAndRelations( vertices, arrows, rels );;
a := DgGenerator( S, "a" );;
b := DgGenerator( S, "b" );;
h := DgGenerator( S, "h" );;
ab := PreCompose( a, b );;
Differential( h ) = ab;
#! true
not IsZeroForMorphisms( ab[0] );
#! true
IsClosedDgComplexMorphism( ab );
#! true
IsExactDgComplexMorphism( ab );
#! true
Differential( WitnessForExactnessOfDgComplexMorphism( ab ) ) = ab;
#! true
HomStructure( Source( h ), Range( h ), HomStructure( h ) ) = h;
#! true
IsWellDefinedForMorphisms( EmbeddingOfGeneratedDgHom( Source( h ), Range( h ) ) );
#! true
R := GeneratedDgSubcategory( List( SetOfObjects( S ), UnderlyingCell ),
         [ UnderlyingCell( a ), UnderlyingCell( b ) ] );;
not IsInGeneratedDgSubcategory( R, UnderlyingCell( h ) );
#! true
p := AsSubcategoryCell( R, UnderlyingCell( ab ) );;
IsWellDefinedForMorphisms( p ) and IsClosedDgComplexMorphism( p );
#! true
not IsExactDgComplexMorphism( p );
#! true
IsWellDefinedForMorphisms( HomStructure( a, b ) );
#! true
Length( BasisOfHomogeneousDgMorphisms( Source( h ), Range( h ), -1 ) ) = 1;
#! true
U := GeneratedDgSubcategory( [ UnderlyingCell( Source( h ) ),
         UnderlyingCell( Range( h ) ) ], [ UnderlyingCell( h ) ] );;
IsInGeneratedDgSubcategory( U, UnderlyingCell( ab ) );
#! true
IsExactDgComplexMorphism( AsSubcategoryCell( U, UnderlyingCell( ab ) ) );
#! true
#! @EndExample
