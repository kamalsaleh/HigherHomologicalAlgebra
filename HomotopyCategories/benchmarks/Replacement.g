# SPDX-License-Identifier: GPL-2.0-or-later
# Run each case and order in a fresh GAP process.
# Set example to "A3", "Beilinson", "chain" or "long", copies to a positive integer
# and recursiveFirst to true or false before reading this file.
LoadPackage( "HomotopyCategories", false );;
ReadPackage( "HomotopyCategories", "benchmarks/AdjunctionReference.g" );;
Assert( 0, example in [ "A3", "Beilinson", "chain", "long" ] and IsPosInt( copies ) );
measure := function( label, compute )
    local t, b, result;
    t := Runtime();
    b := TotalMemoryAllocated();
    result := compute();
    Print( label, " ", Runtime() - t, " ms ", TotalMemoryAllocated() - b, " bytes\n" );
    return result;
end;;
k := HomalgFieldOfRationals();;
if example = "Beilinson" then
    paths := PathCategory( FinQuiver( "q(u,v,w)[a:u->v,b:u->v,c:u->v,x:v->w,y:v->w,z:v->w]" ) );;
    paths := paths / [ [ paths.ay, paths.bx ], [ paths.az, paths.cx ], [ paths.bz, paths.cy ] ];;
else
    paths := PathCategory( FinQuiver( "q(u,v,w)[a:u->v,b:v->w]" ) );;
fi;
A := AlgebroidFromDataTables( k[paths] );;
D := AdditiveClosure( A );;
K := HomotopyCategoryByCochains( D );;
P := List( SetOfObjects( A ), x -> CreateComplex( K, x / D, 0 ) );;
if example = "chain" then
    seq := LeftTiltingMutation( CreateStrongExceptionalSequence( P ), 2 ).sequence;;
else
    seq := LeftTiltingMutation( CreateStrongExceptionalSequence( P ), 1 ).sequence;;
fi;
G := ReplacementFunctor( seq );;
H := RangeOfFunctor( G );;
sample := function( x )
    local terms;
    terms := ListWithIdenticalEntries( copies, x );
    if example = "long" then
        terms := Concatenation( List( [ 0 .. 2 ], j -> List( terms, y -> Shift( y, j ) ) ) );
    fi;
    return DirectSum( K, terms );
end;;
if example = "chain" then
    terms := List( SetOfObjects( seq ), x -> x / DefiningCategory( H ) );;
    differentials := List( [ 1, 2 ], i -> BasisOfExternalHom( terms[i], terms[i+1] )[1] );;
    sourceObject := sample( ApplyFunctor( ConvolutionFunctor( seq ), CreateComplex( H, differentials, -1 ) ) );;
    targetObject := sourceObject;;
else
    sourceObject := sample( P[1] );;
    targetObject := sample( P[2] );;
fi;
arrows := BasisOfExternalHom( K, sourceObject, targetObject );;
f := arrows[1];;
g := arrows[Length( arrows )] + f;;
Print( example, " ", copies, " recursiveFirst=", recursiveFirst, "\n" );
S := measure( "source", {} -> ApplyFunctor( G, sourceObject ) );;
T := measure( "target", {} -> ApplyFunctor( G, targetObject ) );;
recursive := h -> HC_LIFT_REPLACEMENT( seq, H, S, h, T, targetObject, 0 );;
adjunction := h -> TransposeByHomBasis( seq, S, T, PreCompose( K,
    IsomorphismFromConvolutionOfExceptionalReplacement( seq, sourceObject ), h ) );;
if recursiveFirst then
    order := [ [ "recursive", recursive ], [ "adjunction", adjunction ] ];;
else
    order := [ [ "adjunction", adjunction ], [ "recursive", recursive ] ];;
fi;
results := List( order, pair -> List( [ f, g ], h -> measure( pair[1], {} -> pair[2]( h ) ) ) );;
Assert( 0, ForAll( [ 1, 2 ], i -> IsCongruentForMorphisms( H, results[1][i], results[2][i] ) ) );
Print( "Congruent\n" );
