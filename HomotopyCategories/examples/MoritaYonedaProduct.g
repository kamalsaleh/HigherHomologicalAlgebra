# SPDX-License-Identifier: GPL-2.0-or-later
#! @Chapter Examples and Tests
#! @Section A Yoneda product in global dimension two under Morita equivalence

#! This example uses CategoricalTowers dev-8 (821d94c).
#! Start with the bound quiver $1 \to 2 \to 3$ with its length-two
#! path set to zero. Form a one-object algebroid $A$ on the direct sum
#! of the three vertices with the middle vertex repeated. The repeated
#! summand makes the passage to the basic algebroid nontrivial.

#! @Example
LoadPackage( "FunctorCategories", false );;
LoadPackage( "HomotopyCategories", false );;
k := HomalgFieldOfRationals( );;
Q := FinQuiver( "q(1,2,3)[a:1->2,b:2->3]" );;
L := k[PathCategory( Q )];;
R := AlgebroidFromDataTables( L / [ PreCompose( L.a, L.b ) ] );;
D := AdditiveClosure( R );;
vertices := SetOfObjects( R );;
H := ObjectConstructor( D, vertices{[ 1, 2, 2, 3 ]} );;
A := AlgebroidOfFullSubcategory( D, [ H ] );;
B := BasicAlgebroid( A );;
[ Dimension( A ), Dimension( B ) ];
#! [ 10, 5 ]
[ IsAdmissibleAlgebroid( A ), IsAdmissibleAlgebroid( B ) ];
#! [ false, true ]
#! @EndExample

#! Identify the arrows of $B$ by incidence since the basic algebroid
#! can relabel vertices. Number the simples in path order. Presheaves
#! are contravariant, so the two extensions go in the opposite direction.

#! @Example
PA := PreSheaves( A );;
PB := PreSheaves( B );;
[ IsAbelianCategoryWithEnoughProjectives( PB ),
  IsAbelianCategoryWithEnoughInjectives( PB ) ];
#! [ true, true ]
KB := HomotopyCategoryByCochains( PB );;
arrows := SetOfGeneratingMorphisms( B );;
a := First( arrows, f -> ForAny( arrows, g -> Range( f ) = Source( g ) ) );;
b := First( arrows, g -> Source( g ) = Range( a ) );;
IsZeroForMorphisms( B, PreCompose( B, a, b ) );
#! true
Y := YonedaEmbeddingOfSourceCategory( PB );;
Ya := ApplyFunctor( Y, a );;
Yb := ApplyFunctor( Y, b );;
simples := [ Source( Ya ), CokernelObject( Ya ), CokernelObject( Yb ) ];;
stalk := M -> CreateComplex( KB, [ UniversalMorphismIntoZeroObject( M ) ], 0 );;
S := List( simples, stalk );;
#! @EndExample

#! The simple modules have projective dimensions zero, one and two.
#! This gives an upper bound of two on the global dimension. The
#! nonzero degree-two product below proves that the bound is sharp.
#! Use bounded projective resolutions for both arguments so that the
#! representatives of the two degree-one classes compose after shifting.

#! @Example
P := List( S, s -> ProjectiveResolution( s, true ) );;
support := C -> Filtered( [ LowerBound( C ) .. UpperBound( C ) ],
    n -> not IsZeroForObjects( C[n] ) );;
List( P, support );
#! [ [ 0 ], [ -1, 0 ], [ -2, -1, 0 ] ]
ext := { i, j, n } -> BasisOfExternalHom( KB, P[i], Shift( P[j], n ) );;
extDims := n -> List( [ 1 .. 3 ],
    i -> List( [ 1 .. 3 ], j -> Length( ext( i, j, n ) ) ) );;
extDims( 1 );
#! [ [ 0, 0, 0 ], [ 1, 0, 0 ], [ 0, 1, 0 ] ]
extDims( 2 );
#! [ [ 0, 0, 0 ], [ 0, 0, 0 ], [ 1, 0, 0 ] ]
#! @EndExample

#! Splice the extensions of $S_3$ by $S_2$ and of $S_2$ by $S_1$.
#! In the homotopy category this is the composite of the first map
#! with the shift of the second. For these bases the composite is
#! the negative of the degree-two basis vector. Its nonvanishing is
#! independent of the choice of bases.

#! @Example
alpha := ext( 3, 2, 1 )[1];;
beta := ext( 2, 1, 1 )[1];;
product := PreCompose( KB, alpha, Shift( beta, 1 ) );;
[ IsWellDefined( product ), IsZeroForMorphisms( product ) ];
#! [ true, false ]
IsCongruentForMorphisms( KB, product, -ext( 3, 1, 2 )[1] );
#! true
#! @EndExample

#! Compute the same space using an injective resolution of $S_1$.
#! The comparison from its projective resolution through the stalk to
#! the injective resolution carries the product to a nonzero class.

#! @Example
j1 := QuasiIsomorphismIntoInjectiveResolution( S[1], true );;
I1 := Range( j1 );;
p1 := QuasiIsomorphismFromProjectiveResolution( S[1], true );;
bridge := PreCompose( KB, p1, j1 );;
mixed := PreCompose( KB, product, Shift( bridge, 2 ) );;
support( I1 );
#! [ 0, 1, 2 ]
[ Length( BasisOfExternalHom( KB, S[3], Shift( I1, 2 ) ) ),
  IsZeroForMorphisms( mixed ) ];
#! [ 1, false ]
#! @EndExample

#! Transport both factors and their product to the original presentation.
#! The three simples now have dimensions one, two and one. Compare
#! composing before transport with composing after transport.

#! @Example
F := MoritaEquivalenceToPreSheavesOfBasicAlgebroid( A );;
G := MoritaEquivalenceFromPreSheavesOfBasicAlgebroid( A );;
KF := ExtendFunctorToHomotopyCategoriesByCochains( F );;
KG := ExtendFunctorToHomotopyCategoriesByCochains( G );;
KA := HomotopyCategoryByCochains( PA );;
List( simples, s -> RankOfObject( ApplyFunctor( G, s )( A.X1 ) ) );
#! [ 1, 2, 1 ]
ga := ApplyFunctor( KG, alpha );;
gb := ApplyFunctor( KG, beta );;
gp := ApplyFunctor( KG, product );;
composite := PreCompose( KA, ga, Shift( gb, 1 ) );;
Length( BasisOfExternalHom( KA, Source( gp ), Range( gp ) ) );
#! 1
[ IsZeroForMorphisms( KA, gp ),
  IsCongruentForMorphisms( KA, composite, gp ) ];
#! [ false, true ]
#! @EndExample

#! Finally use the lifted counit to identify the round trip of the
#! product with the original morphism modulo homotopy.

#! @Example
eps := ExtendNaturalTransformationToHomotopyCategoriesByCochains(
    CounitOfMoritaEquivalenceOfPreSheaves( A ) );;
u := ApplyNaturalTransformation( eps, Source( product ) );;
v := ApplyNaturalTransformation( eps, Range( product ) );;
IsCongruentForMorphisms( KB,
    PreCompose( KB, ApplyFunctor( KF, gp ), v ),
    PreCompose( KB, u, product ) );
#! true
#! @EndExample
