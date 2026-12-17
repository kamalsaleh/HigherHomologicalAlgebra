# SPDX-License-Identifier: GPL-2.0-or-later
#! @Chapter Examples and Tests
#! @Section The graded Yoneda algebra of a bound quiver

#! Work over the rationals. A presheaf reverses arrows, so the two
#! degree-one classes go from 3 to 2 and from 2 to 1.
#! The algebra has global dimension two, hence the resolutions terminate.

#! @Example
LoadPackage( "FunctorCategories", false );;
LoadPackage( "HomotopyCategories", false );;
k := HomalgFieldOfRationals( );;
Q := RightQuiver( "q(1,2,3)[a:1->2,b:2->3]" );;
L := k[FreeCategory( Q )];;
B := AlgebroidFromDataTables( L / [ PreCompose( L.a, L.b ) ] );;
IsAdmissibleAlgebroid( B );
#! true
PB := PreSheaves( B );;
KB := HomotopyCategoryByCochains( PB );;
Y := YonedaEmbeddingOfSourceCategory( PB );;
Ya := ApplyFunctor( Y, B.a );;
Yb := ApplyFunctor( Y, B.b );;
simples := [ Source( Ya ), CokernelObject( Ya ), CokernelObject( Yb ) ];;
stalk := M -> CreateComplex( KB, [ UniversalMorphismIntoZeroObject( M ) ], 0 );;
S := List( simples, stalk );;
P := List( S, s -> ProjectiveResolution( s, true ) );;
#! @EndExample

#! For a nonempty list of bounded projective resolutions in cochain
#! degrees at most zero, record each basis map by source, target and
#! degree. The width of the common interval bounds all positive shifts
#! with overlapping support. Each block stores the offset of its first
#! coordinate. Multiply left times right by applying the right map first.
#! The function assumes rational coordinates in the external Hom bases.

#! @Example
YonedaAlgebraFromResolutions := function( K, resolutions )
    local n, indices, bound, blocks, basis, labels, degrees, d, i, j, block,
          dim, table, x, y, l, r, h, coeffs, entries, t, algebra;
    n := Length( resolutions );
    indices := [ 1 .. n ];
    bound := Maximum( List( resolutions, UpperBound ) )
             - Minimum( List( resolutions, LowerBound ) );
    blocks := [];
    basis := [];
    labels := [];
    degrees := [];
    for d in [ 0 .. bound ] do
        blocks[d+1] := List( indices, i -> [] );
        for i in indices do
            for j in indices do
                block := BasisOfExternalHom( K, resolutions[i], Shift( resolutions[j], d ) );
                blocks[d+1][i][j] := Length( basis );
                Append( basis, block );
                Append( labels, List( block, f -> [ i, j, d ] ) );
                Append( degrees, ListWithIdenticalEntries( Length( block ), d ) );
            od;
        od;
    od;
    dim := Length( basis );
    table := EmptySCTable( dim, 0 );
    for x in [ 1 .. dim ] do
        l := labels[x];
        for y in [ 1 .. dim ] do
            r := labels[y];
            d := r[3] + l[3];
            if r[2] = l[1] and d <= bound then
                h := PreCompose( K, basis[y], Shift( basis[x], r[3] ) );
                coeffs := CoefficientsOfMorphism( K, h );
                entries := [];
                for t in [ 1 .. Length( coeffs ) ] do
                    if not IsZero( coeffs[t] ) then
                        Append( entries, [ coeffs[t], blocks[d+1][r[1]][l[2]] + t ] );
                    fi;
                od;
                SetEntrySCTable( table, x, y, entries );
            fi;
        od;
    od;
    algebra := AlgebraByStructureConstants( Rationals, table );
    return rec( algebra := algebra, basis := BasisVectors( Basis( algebra ) ),
        maps := basis, labels := labels, degrees := degrees );
end;;
data := YonedaAlgebraFromResolutions( KB, P );;
alg := data.algebra;;
data.labels;
#! [ [ 1, 1, 0 ], [ 2, 2, 0 ], [ 3, 3, 0 ],
#!   [ 2, 1, 1 ], [ 3, 2, 1 ], [ 3, 1, 2 ] ]
[ Dimension( alg ), IsAssociative( alg ), Dimension( RadicalOfAlgebra( alg ) ) ];
#! [ 6, true, 3 ]
v := data.basis;;
One( alg ) = v[1] + v[2] + v[3];
#! true
v[4] * v[5] = -v[6];
#! true
#! @EndExample

#! Normalize the last basis vector to the product. The output encodes
#! each nonzero product by its position in the normalized basis, with
#! zero denoting a vanishing product. Verify all products independently
#! against the matrix units in the upper triangular matrix algebra.

#! @Example
w := Concatenation( v{[ 1 .. 5 ]}, [ v[4] * v[5] ] );;
index := z -> Position( Concatenation( [ Zero( alg ) ], w ), z ) - 1;;
mult := List( w, x -> List( w, y -> index( x * y ) ) );;
mult;
#! [ [ 1, 0, 0, 4, 0, 6 ], [ 0, 2, 0, 0, 5, 0 ],
#!   [ 0, 0, 3, 0, 0, 0 ], [ 0, 4, 0, 0, 6, 0 ],
#!   [ 0, 0, 5, 0, 0, 0 ], [ 0, 0, 6, 0, 0, 0 ] ]
matrixUnits := List( data.labels, function( label )
    local m;
    m := NullMat( 3, 3, Rationals );
    m[label[2]][label[1]] := 1;
    return m;
end );;
images := Concatenation( [ NullMat( 3, 3, Rationals ) ], matrixUnits );;
ForAll( [ 1 .. 6 ], i -> ForAll( [ 1 .. 6 ], j ->
    matrixUnits[i] * matrixUnits[j] = images[1 + mult[i][j]] ) );
#! true
ForAll( data.labels, t -> t[1] - t[2] = t[3] );
#! true
#! @EndExample
