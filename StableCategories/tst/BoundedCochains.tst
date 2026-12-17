# SPDX-License-Identifier: GPL-2.0-or-later
#@local k, B, A, C, D, S, K, V, M, P, top, socle
#@local x, T, f, g, eq, i, p, a, b, h, n, Q
#@local J, W, r, sigma, Z, j, q, l, u, F, G, eta
#@local eps, v, w, H, R, e, X, Y, L, tri

gap> LoadPackage( "HomotopyCategories", false );;
gap> LoadPackage( "StableCategories", false );;

# Finite-dimensional modules over the dual numbers.
gap> k := HomalgFieldOfRationals( );;
gap> B := k[PathCategory( FinQuiver( "co(v)[x:v->v]" ) )];;
gap> A := AlgebroidFromDataTables( B / [ B.x^2 ] );;
gap> C := PreSheaves( A : check_admissibility := true );;
gap> D := ComplexesCategoryByCochains( C : FinalizeCategory := false );;
gap> AddDegreewiseSplitExactStructure( D );
gap> Finalize( D );;
gap> S := StableCategoryOfFrobeniusCategory( D );;
gap> K := HomotopyCategoryByCochains( C );;
gap> IsIdenticalObj( AmbientCategory( K ), D );
true
gap> eq := IsCongruentForMorphisms;;

# Multiplication by x up to a nonzero scalar, via the simple M.
gap> V := 1 / Target( C );;
gap> M := CreatePreSheafByValues( C, Pair( [ V ], [ ZeroMorphism( V, V ) ] ) );;
gap> P := IndecomposableProjectiveObjects( C )[1];;
gap> top := BasisOfExternalHom( P, M )[1];;
gap> socle := BasisOfExternalHom( M, P )[1];;
gap> x := PreCompose( top, socle );;
gap> not IsZeroForMorphisms( x ) and IsZeroForMorphisms( PreCompose( x, x ) );
true
gap> IsEpimorphism( top ) and not IsDeflation( CreateComplexMorphism( D, top, 0 ) );
true

# T is concentrated in degrees 0 and 1. The homotopy h^1 = id_P
# gives f = dh + hd, whereas g induces zero on cohomology only.
gap> T := CreateComplex( D, [ x ], 0 );;
gap> f := CreateComplexMorphism( D, T, [ x, x ], 0, T );;
gap> g := CreateComplexMorphism( D, T, [ x, ZeroMorphism( P, P ) ], 0, T );;
gap> IsWellDefined( f ) and IsWellDefined( g );
true
gap> not IsZeroForMorphisms( f ) and not IsZeroForMorphisms( g );
true
gap> eq( f[0], PreCompose( T^0, IdentityMorphism( P ) ) );
true
gap> eq( f[1], PreCompose( IdentityMorphism( P ), T^0 ) );
true
gap> ForAll( [ 0, 1 ], n -> IsZeroForMorphisms( CohomologyFunctorialAt( g, n ) ) );
true

# StableCategories computes factorizations through sums of disks.
# These are split degree by degree, but not as cochain maps.
gap> i := InflationIntoSomeExactInjectiveObject( T );;
gap> p := DeflationFromSomeExactProjectiveObject( T );;
gap> IsWellDefined( i ) and IsWellDefined( p );
true
gap> IsInflation( i ) and not IsSplitMonomorphism( i );
true
gap> IsDeflation( p ) and not IsSplitEpimorphism( p );
true
gap> IsConflationPair( i, ExactCokernelProjection( i ) );
true
gap> IsConflationPair( ExactKernelEmbedding( p ), p );
true
gap> a := LiftAlongDeflationFromSomeExactProjectiveObject( f );;
gap> b := ColiftAlongInflationIntoSomeExactInjectiveObject( f );;
gap> eq( PreCompose( a, p ), f ) and eq( PreCompose( i, b ), f );
true

# Independently check the witness returned by HomotopyCategories.
gap> IsHomotopicToZeroMorphism( f ) and not IsHomotopicToZeroMorphism( g );
true
gap> h := WitnessForBeingHomotopicToZeroMorphism( f / K );;
gap> for n in [ 0, 1 ] do
>     Assert( 0, eq( f[n], PreCompose( h[n], T^(n-1) ) + PreCompose( T^n, h[n+1] ) ) );
> od;
gap> Length( BasisOfExternalHom( T, T ) ) = 3;
true
gap> for Q in [ S, K ] do
>     Assert( 0, IsZeroForMorphisms( f / Q ) and not IsZeroForMorphisms( g / Q ) );
>     Assert( 0, eq( (g + f) / Q, g / Q ) );
>     Assert( 0, IsZeroForObjects( Source( p ) / Q ) and IsZeroForObjects( Target( i ) / Q ) );
>     Assert( 0, Length( BasisOfExternalHom( T / Q, T / Q ) ) = 2 );
> od;

gap> F := StableHomotopyEquivalence( S );;
gap> G := InverseForMorphisms( F );;
gap> IsIdenticalObj( InverseForMorphisms( G ), F );
true
gap> eq( F( (g + f) / S ), g / K ) and eq( G( (g + f) / K ), g / S );
true
gap> eta := CommutativityNaturalTransformationWithShiftFunctor( F );;
gap> eps := CommutativityNaturalTransformationWithShiftFunctor( G );;
gap> L := CreateComplex( D, P, 0 );;
gap> a := CreateComplexMorphism( D, T, [ IdentityMorphism( P ) ], 0, L );;
gap> IsWellDefined( a );
true
gap> for v in [ g, a, g + f ] do
>     for b in [ [ F, G, eta, v / S ], [ G, F, eps, v / K ] ] do
>         H := b[1];
>         R := b[2];
>         e := b[3];
>         w := b[4];
>         X := Source( w );
>         Y := Target( w );
>         Assert( 0, eq( H( IdentityMorphism( X ) ), IdentityMorphism( H( X ) ) ) );
>         Assert( 0, IsEqualForObjects( R( H( X ) ), X ) and eq( R( H( w ) ), w ) );
>         Assert( 0, eq( PreCompose( H( ShiftOfMorphism( w ) ), e( Y ) ),
>             PreCompose( e( X ), ShiftOfMorphism( H( w ) ) ) ) );
>         Assert( 0, eq( PreCompose( R( e( X ) ),
>             CommutativityNaturalTransformationWithShiftFunctor( R )( H( X ) ) ),
>             IdentityMorphism( ShiftOfObject( X ) ) ) );
>     od;
> od;

# Compare suspension with the signed shift. On I(T)^n the map
# (a,b) -> a - d^n b annihilates i, so descends to its cokernel.
gap> J := Target( i );;
gap> W := UnderlyingCell( ShiftOfObject( T / K ) );;
gap> r := CreateComplexMorphism( D, J,
>     n -> UniversalMorphismFromDirectSum( [ IdentityMorphism( T[n+1] ), -(T^n) ] ), W );;
gap> sigma := ExactCokernelColift( i, r );;
gap> eq( sigma, UnderlyingCell( eta( T / S ) ) );
true
gap> eq( PreCompose( sigma, UnderlyingCell( eps( T / K ) ) ), IdentityMorphism( Source( sigma ) ) );
true
gap> eq( PreCompose( UnderlyingCell( eps( T / K ) ), sigma ), IdentityMorphism( W ) );
true
gap> IsEqualForObjects( Source( sigma ), UnderlyingCell( ShiftOfObject( T / S ) ) );
true
gap> IsWellDefined( sigma ) and IsIsomorphism( sigma );
true

# The compatible pair ((a,b) -> (a-db,g b), y -> (0,y))
# identifies the exact pushout with the ordinary mapping cone of g.
gap> Z := UnderlyingCell( StandardConeObject( g / K ) );;
gap> j := UnderlyingCell( MorphismIntoStandardConeObject( g / K ) );;
gap> q := UnderlyingCell( MorphismFromStandardConeObject( g / K ) );;
gap> l := CreateComplexMorphism( D, J, n -> UniversalMorphismIntoDirectSum( [ r[n],
>     PreCompose( ProjectionInFactorOfDirectSum( [ T[n+1], T[n] ], 2 ), g[n] ) ] ), Z );;
gap> u := UniversalMorphismFromExactPushout( i, g, l, j );;
gap> IsEqualForObjects( Source( u ), UnderlyingCell( StandardConeObject( g / S ) ) );
true
gap> IsWellDefined( u ) and IsIsomorphism( u );
true
gap> eq( PreCompose( UnderlyingCell( MorphismIntoStandardConeObject( g / S ) ), u ), j );
true
gap> Assert( 0, eq( PreCompose( u, q ),
>     PreCompose( UnderlyingCell( MorphismFromStandardConeObject( g / S ) ), sigma ) ) );;

# Recover a degreewise split conflation and its triangle.
gap> tri := ConflationFromExactTriangle( StandardExactTriangle( g / S ) );;
gap> IsConflationPair( tri.inflation, tri.deflation );
true
gap> IsWellDefined( tri.toOriginal ) and IsWellDefined( tri.fromOriginal );
true
gap> eq( PreCompose( tri.toOriginal, tri.fromOriginal ), IdentityMorphism( tri.triangle ) );
true

# Compare CAP's transported triangles with the standard ones.
gap> tri := ExtendFunctorToCategoryOfTriangles( F )( StandardExactTriangle( g / S ) );;
gap> eq( tri^0, g / K );
true
gap> eq( PreCompose( tri^1, u / K ), j / K );
true
gap> eq( PreCompose( u / K, q / K ), tri^2 );
true
gap> tri := ExtendFunctorToCategoryOfTriangles( G )( StandardExactTriangle( g / K ) );;
gap> eq( tri^0, g / S );
true
gap> eq( PreCompose( MorphismIntoStandardConeObject( g / S ), u / S ), tri^1 );
true
gap> eq( PreCompose( u / S, tri^2 ), MorphismFromStandardConeObject( g / S ) );
true
