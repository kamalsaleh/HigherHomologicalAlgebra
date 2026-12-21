# SPDX-License-Identifier: GPL-2.0-or-later
#! @Chapter Examples
#! @Section Invariants and isomorphisms of deformed Kronecker squares
#! The two adjoint actions preserve the trace form on E,H,F. For a
#! coefficient matrix T the contraction T G T^t G transforms by similarity.
#! Its trace, det(T) and second elementary symmetric function have degrees
#! 2, 3 and 4. These concern the connected action on cohomology only.
#! @Example
LoadPackage( "FunctorCategories", false );;
LoadPackage( "DerivedCategories", false );;
ReadPackage( "DerivedCategories", "examples/HochschildDeformations.g" );;
hhInvariants := function( t )
    local T, G, S;
    T := List( [ 0 .. 2 ], i -> t{[ 3*i+1 .. 3*i+3 ]} );
    G := [ [ 0, 0, 1 ], [ 0, 2, 0 ], [ 1, 0, 0 ] ];
    S := T * G * TransposedMat( T ) * G;
    return [ TraceMat( S ), DeterminantMat( T ), (TraceMat( S )^2 - TraceMat( S*S )) / 2 ];
end;;
#! @EndExample
#! Encode the two branches by four product rows each, first arrow
#! varying slowly. Keep all four output generators even at a rank drop.
#! @Example
squareProducts := function( t )
    local values;
    values := productsAt( t );
    return List( Cartesian( [ 2, 3 ], [ 1, 2 ], [ 1, 2 ] ), function( a )
        local i;
        i := PositionProperty( pairsHH, s -> s.v = [ 1, a[1], 4 ] and s.e = a{[ 2, 3 ]} );
        return List( EntriesOfHomalgMatrixAsListList( UnderlyingMatrix( values[i] ) )[1], Rat );
    end );
end;;
squareAlgebroid := function( rows )
    local V, homs, product, a, b;
    V := SetOfObjects( A );
    homs := List( V, a -> List( V, b -> rec( basis := BasisOfExternalHom( a, b ), pivot := 1 ) ) );
    for a in [ 1 .. 4 ] do
        for b in Difference( [ 1 .. 4 ], [ a ] ) do
            homs[a][b].pivot := fail;
        od;
    od;
    product := function( i, f, g, j )
        local h, r, s;
        h := ObjectIndex( Range( f ) );
        if i = h or h = j then
            return CoefficientsOfMorphism( PreCompose( f, g ) );
        fi;
        r := PositionProperty( homs[i][h].basis, u -> IsCongruentForMorphisms( u, f ) );
        s := PositionProperty( homs[h][j].basis, u -> IsCongruentForMorphisms( u, g ) );
        return List( rows[4*(h-2)+2*(r-1)+s], c -> c / k );
    end;
    return AlgebroidFromDataTables( FP_LINEAR_TABLES_FOR_HOMS( A, homs, product ) );
end;;
#! @EndExample
#! For invertible branches the transition D between their path bases
#! changes by left and right tensor products of invertible two by two
#! matrices. These preserve the determinant form J up to scale.
#! Thus S changes by conjugation and scaling, or additionally inversion
#! when the branches are exchanged. Both the trace product and the
#! property of being scalar survive inversion and scaling.
#! @Example
squareInvariant := function( rows )
    local B, C, D, J, S;
    B := rows{[ 1 .. 4 ]};
    C := rows{[ 5 .. 8 ]};
    if RankMat( B ) < 4 or RankMat( C ) < 4 then
        return fail;
    fi;
    D := B * C^-1;
    J := [ [ 0, 0, 0, 1 ], [ 0, 0, -1, 0 ], [ 0, -1, 0, 0 ], [ 1, 0, 0, 0 ] ];
    S := D * J * TransposedMat( D ) * J;
    return [ TraceMat( S ) * TraceMat( S^-1 ), S = TraceMat( S )/4 * IdentityMat( 4 ) ];
end;;
#! @EndExample
#! Canonicalize under signed permutations on each edge, branch exchange
#! and arbitrary output basis changes. The first independent rows give
#! output coordinates. Extend them for singular specializations.
#! @Example
squareNormal := function( rows )
    local signs, edges, best, order, a, b, raw, basis, row, normal;
    signs := List( Cartesian( [ 1, -1 ], [ 1, -1 ] ), DiagonalMat );
    edges := Concatenation( List( signs, m -> [ m, Reversed( m ) ] ) );
    edges := List( Cartesian( edges, edges{[ 1 .. 4 ]} ), p ->
        rec( left := p[1], right := p[2], change := KroneckerProduct( p[1], p[2] ) ) );
    best := fail;
    for order in [ [ 1, 2, 3, 4 ], [ 1, 3, 2, 4 ] ] do
        for a in edges do
            for b in edges do
                raw := Concatenation( a.change * rows{[ 4*order[2]-7 .. 4*order[2]-4 ]},
                    b.change * rows{[ 4*order[3]-7 .. 4*order[3]-4 ]} );
                basis := [ ];
                for row in Concatenation( raw, IdentityMat( 4 ) ) do
                    if RankMat( Concatenation( basis, [ row ] ) ) > Length( basis ) then
                        Add( basis, row );
                    fi;
                    if Length( basis ) = 4 then
                        break;
                    fi;
                od;
                normal := raw * basis^-1;
                if best = fail or normal < best.rows then
                    best := rec( rows := normal, order := order, output := basis, edges := [ a, b ] );
                fi;
            od;
        od;
    od;
    return best;
end;;
#! @EndExample
#! Compose the two recorded changes through the common normal form.
#! A mismatch leaves isomorphism by unrestricted edge changes open.
#! @Example
squareTransport := function( B, C, src, dst )
    local F, V;
    V := SetOfObjects( C );
    F := CapFunctor( "Transport through the square normal form", B, C );
    AddObjectFunction( F, a -> V[dst.order[Position( src.order, ObjectIndex( a ) )]] );
    AddMorphismFunction( F, function( S, f, T )
        local i, j, change, row;
        i := Position( src.order, ObjectIndex( Source( f ) ) );
        j := Position( src.order, ObjectIndex( Range( f ) ) );
        if i = j or IsEmpty( CoefficientsList( f ) ) then
            return MorphismConstructor( C, S, CoefficientsList( f ), T );
        elif i = 1 and j = 4 then
            change := src.output^-1 * dst.output;
        elif i = 1 then
            change := src.edges[j-1].left^-1 * dst.edges[j-1].left;
        else
            change := src.edges[i-1].right^-1 * dst.edges[i-1].right;
        fi;
        row := List( CoefficientsList( f ), Rat ) * change;
        return MorphismConstructor( C, S, List( row, c -> c / k ), T );
    end );
    return F;
end;;
squareIsomorphismOrFail := function( t, u )
    local r, s, a, b, B, C;
    r := squareProducts( t );
    s := squareProducts( u );
    a := squareNormal( r );
    b := squareNormal( s );
    if a.rows <> b.rows then
        return fail;
    fi;
    B := squareAlgebroid( r );
    C := squareAlgebroid( s );
    return [ squareTransport( B, C, a, b ), squareTransport( C, B, b, a ) ];
end;;
#! @EndExample
#! Verify preservation of all basis products, identities and both
#! round trips. Linearity extends the checks to arbitrary morphisms.
#! @Example
checkSquareTransport := function( F, G )
    local V, basis, f, g;
    V := SetOfObjects( SourceOfFunctor( F ) );
    basis := Concatenation( List( Cartesian( V, V ), p -> BasisOfExternalHom( p[1], p[2] ) ) );
    for f in basis do
        if not IsCongruentForMorphisms( G( F( f ) ), f ) then
            return false;
        fi;
        for g in Filtered( basis, u -> IsEqualForObjects( Range( f ), Source( u ) ) ) do
            if not IsCongruentForMorphisms( F( PreCompose( f, g ) ), PreCompose( F( f ), F( g ) ) ) then
                return false;
            fi;
        od;
    od;
    return ForAll( V, a -> IsOne( F( IdentityMorphism( a ) ) ) );
end;;
eSquare := [ 1, 0, 0, 0, 0, 0, 0, 0, 0 ];;
hSquare := [ 0, 0, 0, 0, 1/2, 0, 0, 0, 0 ];;
diagSquare := [ 1, 0, 0, 0, 1, 0, 0, 0, 1 ];;
directions := [ originHH, eSquare, hSquare, diagSquare ];;
List( directions, hhInvariants );
#! [ [ 0, 0, 0 ], [ 0, 0, 0 ], [ 1, 0, 0 ], [ 6, 1, 9 ] ]
List( directions, t -> squareInvariant( squareProducts( t ) ) );
#! [ [ 16, true ], [ 16, false ], [ 0, false ], [ -7/2, false ] ]
isoSquare := squareIsomorphismOrFail( eSquare, -eSquare );;
checkSquareTransport( isoSquare[1], isoSquare[2] ) and checkSquareTransport( isoSquare[2], isoSquare[1] );
#! true
squareIsomorphismOrFail( originHH, eSquare ) = fail;
#! true
#! @EndExample
#! The unipotent adjoint action exp(ad E) sends H to H-2E and
#! F to F+H-E. Check the three polynomials on both factors.
#! @Example
unipotentHH := [ [ 1, 0, 0 ], [ -2, 1, 0 ], [ -1, 1, 1 ] ];;
sampleHH := [ [ 1, 2, 3 ], [ 0, -1, 5 ], [ 2, 3, 4 ] ];;
ForAll( [ TransposedMat( unipotentHH ) * sampleHH, sampleHH * unipotentHH ],
    m -> hhInvariants( Concatenation( m ) ) = hhInvariants( Concatenation( sampleHH ) ) );
#! true
#! @EndExample
