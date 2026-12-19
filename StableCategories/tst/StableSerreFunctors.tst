# SPDX-License-Identifier: GPL-2.0-or-later
gap> START_TEST( "StableSerreFunctors" );
gap> LoadPackage( "StableCategories", false );;
gap> LoadPackage( "FunctorCategories", false );;
gap> k := HomalgFieldOfRationals( );;
gap> B := k[PathCategory( FinQuiver( "dual(o)[x:o->o]" ) )];;
gap> A := AlgebroidFromDataTables( B / [ B.x^3 ] );;
gap> C := PreSheaves( A : check_admissibility := true );;
gap> Y := YonedaEmbedding( A );; z := ApplyFunctor( Y, A.x );;
gap> M := CokernelObject( C, z );; N := CokernelObject( C, PreCompose( z, z ) );;
gap> P := Source( z );;
gap> S := StableCategoryOfFrobeniusCategory( C, MonomorphismIntoInjectiveEnvelopeObject, EpimorphismFromProjectiveCoverObject );;
gap> XX := M / S;; YY := N / S;;
gap> T := DirectSum( [ XX, YY ] );;
gap> f := InjectionOfCofactorOfDirectSum( [ XX, YY ], 1 );;
gap> g := UniversalMorphismFromDirectSum( [ BasisOfExternalHom( XX, YY )[1], IdentityMorphism( YY ) ] );;
gap> eq := IsCongruentForMorphisms;;
gap> check := function( F )
>     local image;
>     image := a -> ApplyFunctor( F, a );
>     return eq( image( IdentityMorphism( T ) ), IdentityMorphism( image( T ) ) )
>        and not IsZeroForMorphisms( image( PreCompose( f, g ) ) )
>        and eq( image( PreCompose( f, g ) ), PreCompose( image( f ), image( g ) ) )
>        and eq( image( 2 * f ), 2 * image( f ) )
>        and IsZeroForMorphisms( image( ZeroMorphism( XX, P / S ) ) );
> end;;
gap> check( RightSerreFunctor( S ) );
true
gap> check( LeftSerreFunctor( S ) );
true
gap> eq( RightSerreMorphism( Opposite( f ) ), Opposite( LeftSerreMorphism( f ) ) );
true

# Check tr_X(f h) = tr_T(h S(f)) independently for each basis element.
gap> trace := function( x, a )
>     local b, n, rows;
>     b := RightSerrePairing( x, x );
>     n := Length( BasisOfExternalHom( x, x ) );
>     rows := List( [ 0 .. n - 1 ], i -> b{i*n+[1..n]} );
>     return CoefficientsOfMorphism( IdentityMorphism( x ) ) * rows * CoefficientsOfMorphism( a );
> end;;
gap> ForAll( BasisOfExternalHom( T, RightSerreObject( XX ) ), h ->
>     trace( XX, PreCompose( f, h ) ) = trace( T, PreCompose( h, RightSerreMorphism( f ) ) ) );
true
gap> STOP_TEST( "StableSerreFunctors", 1 );
