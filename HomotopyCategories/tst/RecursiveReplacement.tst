gap> LoadPackage( "HomotopyCategories", false );;
gap> START_TEST( "RecursiveReplacement" );
gap> k := HomalgFieldOfRationals( );;
gap> A := AlgebroidFromDataTables( k[PathCategory( FinQuiver( "q(u,v,w)[a:u->v,b:v->w]" ) )] );;
gap> D := AdditiveClosure( A );;
gap> K := HomotopyCategoryByCochains( D );;
gap> P := List( SetOfObjects( A ), x -> CreateComplex( K, x / D, 0 ) );;
gap> stalks := CreateStrongExceptionalSequence( P );;
gap> seq := LeftTiltingMutation( stalks, 1 ).sequence;;
gap> padding := function( s, x )
>     local R, c;
>     R := ExceptionalReplacement( s, x, true );
>     c := IsomorphismFromConvolutionOfExceptionalReplacement( s, x );
>     return ForAll( [ 1, 2 ], j -> IsCongruentForMorphisms( K, c,
>         COUNIT_OF_CONVOLUTION_REPLACEMENT_ADJUNCTION(
>             R, UpperBound( R ) + j ) ) );
> end;;
gap> ForAll( [ -1 .. 1 ], i -> padding( stalks, Shift( P[2], i ) ) );
true
gap> padding( seq, P[1] );
true

# Compare the recursive lift with the independent adjunction calculation.
gap> agrees := function( s, f )
>     local G, H, g, c, transpose;
>     G := ReplacementFunctor( s );
>     H := RangeOfFunctor( G );
>     g := ApplyFunctor( G, f );
>     c := IsomorphismFromConvolutionOfExceptionalReplacement( s, Source( f ) );
>     transpose := HC_TRANSPOSE_ALONG_CONVOLUTION( s, Source( g ), Range( g ), PreCompose( c, f ) );
>     return IsWellDefined( g ) and IsCongruentForMorphisms( H, g, transpose );
> end;;
gap> basis := Concatenation( List( P, x -> Concatenation( List( P, y -> BasisOfExternalHom( K, x, y ) ) ) ) );;
gap> Length( basis ) = 6 and ForAll( basis, f -> agrees( seq, f ) );
true
gap> checkGap := function( j )
>     local terms, sum;
>     terms := [ P[2], Shift( P[3], -j ) ];
>     sum := DirectSum( K, terms );
>     return agrees( stalks, InjectionOfCofactorOfDirectSumWithGivenDirectSum( terms, 1, sum ) )
>        and agrees( stalks, ProjectionInFactorOfDirectSumWithGivenDirectSum( terms, 1, sum ) );
> end;;
gap> ForAll( [ 1 .. 3 ], checkGap );
true
gap> pair := CreateStrongExceptionalSequence( P{[1,2]} );;
gap> agrees( pair, BasisOfExternalHom( K, P[2], P[3] )[1] );
true
gap> agrees( seq, ZeroMorphism( P[1], P[2] ) );
true
gap> STOP_TEST( "RecursiveReplacement", 1 );
