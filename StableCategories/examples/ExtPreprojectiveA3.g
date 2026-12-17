# SPDX-License-Identifier: GPL-2.0-or-later

#! @BeginChunk ExtA3Algebra
#! @BeginExample
LoadPackage( "FunctorCategories" );;
LoadPackage( "StableCategories" );;
LoadPackage( "HomotopyCategories" );;
k := HomalgFieldOfRationals( );;
Q := FinQuiver( "preproj(u,v,w)[a:u->v,b:v->u,c:v->w,d:w->v]" );;
B := k[PathCategory( Q )];;
A := AlgebroidFromDataTables( B / [ B.a * B.b, B.d * B.c,
                                    B.b * B.a - B.c * B.d ] );;
Dimension( A );
#! 10
#! @EndExample
#! @EndChunk

#! @BeginChunk ExtA3Modules
#! @BeginExample
C := PreSheaves( A : check_admissibility := true, FinalizeCategory := false );;
AddExactStructureFromAbelianCategory( C );
AddFrobeniusStructure( C, MonomorphismIntoInjectiveEnvelopeObject,
                      EpimorphismFromProjectiveCoverObject );
Finalize( C );;
L := SimpleObjects( C );;
proj := IndecomposableProjectiveObjects( C );;
dv := M -> List( [ 1 .. 3 ],
    i -> RankOfObject( ValuesOfPreSheaf( M )[1][i] ) );;
List( L, dv );
#! [ [ 1, 0, 0 ], [ 0, 1, 0 ], [ 0, 0, 1 ] ]
List( proj, IsInjective );
#! [ true, true, true ]
dim := { M, N } -> Length( BasisOfExternalHom( M, N ) );;
List( proj, P -> List( L, M -> dim( M, P ) ) );
#! [ [ 0, 0, 1 ], [ 0, 1, 0 ], [ 1, 0, 0 ] ]
#! @EndExample
#! @EndChunk

#! @BeginChunk ExtA3Syzygies
#! @BeginExample
S := StableCategoryOfFrobeniusCategory( C );;
U := List( L, M -> M / S );;
sh := ShiftOfObjectByInteger;;
omega := { i, n } -> UnderlyingCell( sh( U[i], -n ) );;
List( [ 0 .. 3 ], n -> dv( omega( 2, n ) ) );
#! [ [ 0, 1, 0 ], [ 1, 1, 1 ], [ 1, 1, 1 ], [ 0, 1, 0 ] ]
List( [ 1 .. 3 ], i -> IsEqualForObjects( omega( i, 3 ), L[4-i] ) );
#! [ true, true, true ]
#! @EndExample
#! @EndChunk

#! @BeginChunk ExtA3Stable
#! @BeginExample
stableExt := n -> List( U, M -> List( U, N -> dim( sh( M, -n ), N ) ) );;
E1 := stableExt( 1 );
#! [ [ 0, 1, 0 ], [ 1, 0, 1 ], [ 0, 1, 0 ] ]
E2 := stableExt( 2 );
#! [ [ 1, 0, 0 ], [ 0, 1, 0 ], [ 0, 0, 1 ] ]
E3 := stableExt( 3 );
#! [ [ 0, 0, 1 ], [ 0, 1, 0 ], [ 1, 0, 0 ] ]
#! @EndExample
#! @EndChunk

#! @BeginChunk ExtA3Resolution
#! @BeginExample
K := HomotopyCategoryByCochains( C );;
stalk := M -> CreateComplex( K, M, 0 );;
T := List( L, stalk );;
R := List( T, M -> ProjectiveResolution( M, false ) );;
Rv := UnderlyingCell( R[2] );;
List( [ 0 .. 3 ], n -> List( L, M -> dim( Rv[-n], M ) ) );
#! [ [ 0, 1, 0 ], [ 1, 0, 1 ], [ 0, 1, 0 ], [ 0, 1, 0 ] ]
List( [ 1 .. 3 ], n -> IsZeroForObjects( CohomologyAt( Rv, -n ) ) );
#! [ true, true, true ]
#! @EndExample
#! @EndChunk

#! @BeginChunk ExtA3Comparison
#! @BeginExample
homotopyExt := n -> List( R, P -> List( T, M ->
    RankOfObject( HomomorphismStructureOnObjects( P, sh( M, n ) ) ) ) );;
[ homotopyExt( 1 ) = E1, homotopyExt( 2 ) = E2, homotopyExt( 3 ) = E3 ];
#! [ true, true, true ]
#! @EndExample
#! @EndChunk

#! @BeginChunk ExtA3Representatives
#! @BeginExample
N := ImageObject( Rv^(-1) );;
d := Rv^(-2);;
q := CoastrictionToImage( d );;
j := ImageEmbedding( d );;
W := Target( q );;
IsCongruentForMorphisms( PreCompose( q, j ), d );
#! true
x := BasisOfExternalHom( W, L[2] )[1];;
s := BasisOfExternalHom( W, proj[1] )[1];;
t := BasisOfExternalHom( proj[1], N )[1];;
y := PreCompose( s, t );;
[ dim( W, N ), dim( W / S, N / S ) ];
#! [ 1, 0 ]
List( [ x, y ], f -> [ IsZeroForMorphisms( f ),
                        IsZeroForMorphisms( f / S ) ] );
#! [ [ false, false ], [ false, true ] ]
#! @EndExample
#! @EndChunk

#! @BeginChunk ExtA3CochainMaps
#! @BeginExample
D := AmbientCategory( K );;
P := CreateComplex( D, List( [ -3 .. -1 ], i -> Rv^i ), -3 );;
representative := f -> CreateComplexMorphism( D, P,
    [ PreCompose( q, f ) ], -2,
    UnderlyingCell( sh( stalk( Target( f ) ), 2 ) ) );;
fx := representative( x );;
fy := representative( y );;
List( [ fx, fy ], IsWellDefined );
#! [ true, true ]
List( [ fx, fy ], f -> [ IsZeroForMorphisms( f ),
                          IsZeroForMorphisms( f / K ) ] );
#! [ [ false, false ], [ false, true ] ]
#! @EndExample
#! @EndChunk

#! @BeginChunk ExtA3Homotopy
#! @BeginExample
h := PreCompose( Colift( j, s ), t );;
IsCongruentForMorphisms( PreCompose( d, h ), fy[-2] );
#! true
V := sh( stalk( N ), 2 );;
[ dim( P, UnderlyingCell( V ) ), dim( R[2], V ) ];
#! [ 1, 0 ]
#! @EndExample
#! @EndChunk
