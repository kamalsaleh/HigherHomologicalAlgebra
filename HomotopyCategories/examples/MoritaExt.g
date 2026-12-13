# SPDX-License-Identifier: GPL-2.0-or-later
#! @Chapter Examples and Tests
#! @Section Transporting an Ext class along a Morita equivalence

#! This example uses the presheaf Morita functors from CategoricalTowers
#! dev-8 (821d94c). We start with the upper triangular matrix algebra
#! over the rationals in the basis $1,x=1+e_{11},y=e_{12}$.
#! The generator $x$ is invertible, so the presentation is not admissible.

#! @Example
LoadPackage( "FunctorCategories", false );;
LoadPackage( "HomotopyCategories", false );;
k := HomalgFieldOfRationals( );;
right := [ [ [0,1,0], [-2,3,0], [0,0,1] ],
           [ [0,0,1], [0,0,2], [0,0,0] ] ];;
left := [ [ [0,1,0], [-2,3,0], [0,0,2] ],
          [ [0,0,1], [0,0,1], [0,0,0] ] ];;
A := AlgebroidFromDataTables( [ k, "q(u)[x:u->u,y:u->u]",
    [ [ [ [], [1], [2] ] ] ], [right], [left] ] );;
B := BasicAlgebroid( A );;
[ IsAdmissibleAlgebroid( A ), IsAdmissibleAlgebroid( B ) ];
#! [ false, true ]
[ Length( SetOfObjects( B ) ), Length( SetOfGeneratingMorphisms( B ) ) ];
#! [ 2, 1 ]
PA := PreSheaves( A );;
PB := PreSheaves( B );;
[ IsAbelianCategoryWithEnoughProjectives( PB ),
  IsAbelianCategoryWithEnoughInjectives( PB ) ];
#! [ true, true ]
#! @EndExample

#! Extend the equivalence and its quasi-inverse degreewise to cochain
#! complexes modulo homotopy. The lifted counit will identify the class
#! obtained after a round trip with the class we started with.

#! @Example
F := MoritaEquivalenceToPreSheavesOfBasicAlgebroid( A );;
G := MoritaEquivalenceFromPreSheavesOfBasicAlgebroid( A );;
KF := ExtendFunctorToHomotopyCategoriesByCochains( F );;
KG := ExtendFunctorToHomotopyCategoriesByCochains( G );;
KA := HomotopyCategoryByCochains( PA );;
KB := HomotopyCategoryByCochains( PB );;
eps := ExtendNaturalTransformationToHomotopyCategoriesByCochains(
    CounitOfMoritaEquivalenceOfPreSheaves( A ) );;
#! @EndExample

#! For the unique arrow $a:b\to c$, Yoneda gives a nonsplit sequence
#! $0\to T=B(-,b)\to B(-,c)\to S\to 0$.
#! The quotient has no section since every map back to the middle term
#! is zero. We list dimensions in the order $b,c$.

#! @Example
a := SetOfGeneratingMorphisms( B )[1];;
Y := YonedaEmbeddingOfSourceCategory( PB );;
i := ApplyFunctor( Y, a );;
T := Source( i );;
S := CokernelObject( PB, i );;
dimvec := M -> List( [ Source( a ), Range( a ) ], x -> RankOfObject( M( x ) ) );;
List( [ T, Range( i ), S ], dimvec );
#! [ [ 1, 0 ], [ 1, 1 ], [ 0, 1 ] ]
[ IsMonomorphism( i ), Length( BasisOfExternalHom( PB, S, Range( i ) ) ) ];
#! [ true, 0 ]
#! @EndExample

#! Stalk complexes alone give zero in degree one in the homotopy category.
#! Resolve the source projectively or the target injectively. Here the
#! one-arrow quiver is hereditary, so both resolutions terminate.
#! The argument <C>true</C> asks for explicit finite bounds.

#! @Example
stalk := M -> CreateComplex( KB, [ UniversalMorphismIntoZeroObject( M ) ], 0 );;
s := stalk( S );;
t := stalk( T );;
Length( BasisOfExternalHom( KB, s, Shift( t, 1 ) ) );
#! 0
p := QuasiIsomorphismFromProjectiveResolution( s, true );;
j := QuasiIsomorphismIntoInjectiveResolution( t, true );;
P := Source( p );;
Ires := Range( j );;
[ IsQuasiIsomorphism( p ), IsQuasiIsomorphism( j ) ];
#! [ true, true ]
support := C -> Filtered( [ LowerBound( C ) .. UpperBound( C ) ],
    n -> not IsZeroForObjects( C[n] ) );;
[ support( P ), support( Ires ) ];
#! [ [ -1, 0 ], [ 0, 1 ] ]
List( [ -1, 0 ], n -> dimvec( P[n] ) );
#! [ [ 1, 0 ], [ 1, 1 ] ]
List( [ 0, 1 ], n -> dimvec( Ires[n] ) );
#! [ [ 1, 1 ], [ 0, 1 ] ]
#! @EndExample

#! Compute the dimensions in degrees zero through two. Compare the two
#! degree-one basis maps in the common space $\mathrm{Hom}_{K(B)}(P,I[1])$.
#! The comparison is modulo homotopy.

#! @Example
dims := { K, U, W } -> List( [ 0 .. 2 ],
    n -> Length( BasisOfExternalHom( K, U, Shift( W, n ) ) ) );;
[ dims( KB, P, t ), dims( KB, s, Ires ) ];
#! [ [ 0, 1, 0 ], [ 0, 1, 0 ] ]
alpha := BasisOfExternalHom( KB, P, Shift( t, 1 ) )[1];;
gamma := BasisOfExternalHom( KB, s, Shift( Ires, 1 ) )[1];;
viaP := PreCompose( KB, alpha, Shift( j, 1 ) );;
viaI := PreCompose( KB, p, gamma );;
[ IsZeroForMorphisms( viaP ), IsCongruentForMorphisms( KB, viaP, viaI ) ];
#! [ false, true ]
#! @EndExample

#! Since $G$ is an exact equivalence it preserves projective and injective
#! resolutions. Thus we can compute Ext on the original side without asking
#! that presentation for projective covers or injective envelopes.

#! @Example
pa := ApplyFunctor( KG, p );;
ja := ApplyFunctor( KG, j );;
[ IsQuasiIsomorphism( pa ), IsQuasiIsomorphism( ja ) ];
#! [ true, true ]
dims( KA, Source( pa ), Source( ja ) );
#! [ 0, 1, 0 ]
dims( KA, Range( pa ), Range( ja ) );
#! [ 0, 1, 0 ]
beta := ApplyFunctor( KG, alpha );;
[ IsWellDefined( beta ), IsZeroForMorphisms( beta ) ];
#! [ true, false ]
u := ApplyNaturalTransformation( eps, P );;
v := ApplyNaturalTransformation( eps, Range( alpha ) );;
[ IsIsomorphism( u ), IsIsomorphism( v ) ];
#! [ true, true ]
IsCongruentForMorphisms( KB,
    PreCompose( KB, ApplyFunctor( KF, beta ), v ),
    PreCompose( KB, u, alpha ) );
#! true
#! @EndExample
