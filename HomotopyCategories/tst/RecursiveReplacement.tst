gap> LoadPackage( "HomotopyCategories", false );;
gap> ReadPackage( "HomotopyCategories", "benchmarks/AdjunctionReference.g" );;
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
>     transpose := TransposeByHomBasis( s, Source( g ), Range( g ), PreCompose( c, f ) );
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

# Check the unit and the shift comparison against the Hom basis.
gap> checkUnitLift := function( s, x )
>     local F, a, b;
>     F := ConvolutionFunctor( s );
>     a := ApplyNaturalTransformation( UnitOfConvolutionReplacementAdjunction( s ), x );
>     b := TransposeByHomBasis( s, x, Range( a ), IdentityMorphism( ApplyFunctor( F, x ) ) );
>     return IsWellDefined( a ) and IsCongruentForMorphisms( a, b );
> end;;
gap> checkShiftLift := function( s, y )
>     local F, G, c, e, a, b;
>     F := ConvolutionFunctor( s );
>     G := ReplacementFunctor( s );
>     c := CommutativityNaturalTransformationWithShiftFunctor( F );
>     e := IsomorphismFromConvolutionOfExceptionalReplacement( s, y );
>     a := CommutativityNaturalTransformationWithShiftFunctor( G )( y );
>     b := TransposeByHomBasis( s, Range( a ), Source( a ),
>         PreCompose( c( ApplyFunctor( G, y ) ), ShiftOfMorphism( e ) ) );
>     return IsWellDefined( a ) and IsCongruentForMorphisms( a, InverseForMorphisms( b ) );
> end;;
gap> checkUnitLift( pair, ApplyFunctor( ReplacementFunctor( pair ), P[3] ) );
true
gap> checkShiftLift( pair, P[3] ) and checkShiftLift( seq, P[1] );
true
gap> line := LeftTiltingMutation( stalks, 2 ).sequence;;
gap> H := SourceOfFunctor( ConvolutionFunctor( line ) );;
gap> terms := List( SetOfObjects( line ), x -> x / DefiningCategory( H ) );;
gap> arrows := List( [ 1, 2 ], i -> BasisOfExternalHom( terms[i], terms[i+1] )[1] );;
gap> chain := CreateComplex( H, arrows, -1 );;
gap> checkUnitLift( line, chain );
true
gap> checkShiftLift( line, ApplyFunctor( ConvolutionFunctor( line ), chain ) );
true

# Both triangle identities and compatibility with shift for a proper
# sequence. The counit at y need not be invertible.
gap> checkProper := function( s, y )
>     local F, G, eta, eps, c, d, x, f, g;
>     F := ConvolutionFunctor( s );
>     G := ReplacementFunctor( s );
>     eta := UnitOfConvolutionReplacementAdjunction( s );
>     eps := CounitOfConvolutionReplacementAdjunction( s );
>     c := CommutativityNaturalTransformationWithShiftFunctor( F );
>     d := CommutativityNaturalTransformationWithShiftFunctor( G );
>     f := a -> ApplyFunctor( F, a );
>     g := a -> ApplyFunctor( G, a );
>     x := g( y );
>     return IsCongruentForMorphisms( PreCompose( f( eta( x ) ), eps( f( x ) ) ), IdentityMorphism( f( x ) ) )
>        and IsCongruentForMorphisms( PreCompose( eta( x ), g( eps( y ) ) ), IdentityMorphism( x ) )
>        and IsCongruentForMorphisms( PreComposeList( [ f( d( y ) ), c( x ), ShiftOfMorphism( eps( y ) ) ] ),
>            eps( ShiftOfObject( y ) ) )
>        and IsCongruentForMorphisms( PreComposeList( [ eta( ShiftOfObject( x ) ), g( c( x ) ), d( f( x ) ) ] ),
>            ShiftOfMorphism( eta( x ) ) );
> end;;
gap> checkProper( pair, P[3] );
true

# Contractible summands can enlarge either bound of the source.
gap> H := SourceOfFunctor( ConvolutionFunctor( seq ) );;
gap> p := CreateComplex( H, seq[1] / DefiningCategory( H ), 0 );;
gap> z := StandardConeObject( IdentityMorphism( p ) );;
gap> checkUnitLift( seq, DirectSum( H, [ p, Shift( z, -2 ) ] ) );
true
gap> checkUnitLift( seq, DirectSum( H, [ p, Shift( z, 1 ) ] ) );
true
gap> checkUnitLift( seq, z );
true
gap> checkShiftLift( seq, Shift( P[1], -2 ) );
true
gap> STOP_TEST( "RecursiveReplacement", 1 );
