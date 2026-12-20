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
gap> STOP_TEST( "RecursiveReplacement", 1 );
