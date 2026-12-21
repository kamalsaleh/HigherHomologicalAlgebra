# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section A finite DG bar resolution
#! The path ab is the differential of h. No normalized strings have length three.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
names := [ "X", "Y", "Z" ];;
arrows := [ [ "a", [ "X", "Y" ], 0 ], [ "b", [ "Y", "Z" ], 0 ],
            [ "h", [ "X", "Z" ], -1 ] ];;
rels := [ [ "d", "a", [] ], [ "d", "b", [] ],
          [ "d", "h", [ [ 1, [ "a", "b" ] ] ] ] ];;
P := PresentedDgCategory( names, arrows, rels );;
K := DgHochschildCochains( P, 2 );;
IsWellDefinedForObjects( K );
#! true
List( [-1..3], n -> Length( DgHochschildRepresentativesOrFail( P, 2, n ) ) );
#! [ 0, 1, 0, 0, 0 ]
a := DgGenerator( P, "a" );; b := DgGenerator( P, "b" );;
h := DgGenerator( P, "h" );;
B := DgBarResolution( P, 2 );;
eps := DgBarAugmentation( P, 2 );;
Range( eps ) = DiagonalDgBimodule( P ) and IsClosedDgMorphism( eps );
#! true
L := AsCochainComplex( ObjectDatum( DgBimoduleAt( B, Source( a ), Range( b ) ) ) );;
IsWellDefinedForObjects( L ) and ForAll( [LowerBound( L )..UpperBound( L )],
    n -> IsZeroForObjects( CohomologyAt( L, n ) ) );
#! true
i := IdentityMorphism( Range( b ) );;
RespectsDgStructureOnMorphism( ObjectDatum( B ), DgTensorProduct( DgOpposite( h ), i ) );
#! true
u := Source( a );; v := Range( b );;
pair := DgBarContraction( u, v, 1 );;
inc := DgComponentAt( DgBarInclusion( P, 1 ), u, v );;
aug := DgComponentAt( DgBarAugmentation( P, 1 ), u, v );;
DifferentialOfMorphism( pair[2] ) = inc - PreCompose( aug, pair[1] );
#! true
IsClosedDgMorphism( pair[1] ) and PreCompose( pair[1], DgComponentAt( eps, u, v ) ) = IdentityMorphism( Source( pair[1] ) );
#! true
#! @EndExample
