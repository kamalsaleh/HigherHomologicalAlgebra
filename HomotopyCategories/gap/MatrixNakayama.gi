# SPDX-License-Identifier: GPL-2.0-or-later
# Under Serre duality a nonzero functional on End(X)/rad End(X)
# corresponds to an almost vanishing map. Compute the annihilator
# inside Hom(X,SX), or dually Hom(S^-1 X,X), in either Hom-finite model.
BindGlobal( "DERIVED_AR_BOUNDARY", function( D, X, Y, ending )
    local rad, id, left, right, solutions, basis;
    rad := BasisOfJacobsonRadicalOfEndomorphismAlgebra( D, X );
    if IsEmpty( rad ) then
        if ending then
            basis := BasisOfExternalHom( D, X, Y );
        else
            basis := BasisOfExternalHom( D, Y, X );
        fi;
        if IsEmpty( basis ) then
            return fail;
        fi;
        return basis[1];
    fi;
    id := IdentityMorphism( D, Y );
    left := List( rad, a -> [ a ] );
    right := List( rad, a -> [ id ] );
    if ending then
        solutions := BasisOfSolutionsOfHomogeneousLinearSystemInLinearCategory( D, left, right );
    else
        solutions := BasisOfSolutionsOfHomogeneousLinearSystemInLinearCategory( D, right, left );
    fi;
    if IsEmpty( solutions ) then
        return fail;
    fi;
    return solutions[1][1];
end );

BindGlobal( "MATRIX_AR_BOUNDARY", function( C, X, ending )
    local K, N, Y;
    K := CapCategory( X );
    if ending then
        N := MatrixNakayamaFunctorOrFail( C );
    else
        N := InverseMatrixNakayamaFunctorOrFail( C );
    fi;
    if IsIdenticalObj( N, fail ) or not IsIdenticalObj( SourceOfFunctor( N ), K )
        or IsZeroForObjects( K, X ) or IsIndecomposableObjectOrFail( K, X ) <> true then
        return fail;
    fi;
    Y := ApplyFunctor( N, X );
    if CanCompute( K, "SimplifyObject" ) then
        Y := SimplifyObject( Y, 1 );
    fi;
    return DERIVED_AR_BOUNDARY( K, X, Y, ending );
end );

InstallMethod( MatrixAlmostVanishingMorphismOrFail, [ IsCapCategory, IsHomotopyCategoryObject ],
    { C, X } -> MATRIX_AR_BOUNDARY( C, X, true ) );
InstallMethod( InverseMatrixAlmostVanishingMorphismOrFail, [ IsCapCategory, IsHomotopyCategoryObject ],
    { C, X } -> MATRIX_AR_BOUNDARY( C, X, false ) );

InstallMethod( MATRIX_TRIANGLE_BOUNDARY, [ IsCapCategory, IsHomotopyCategoryObject, IsBool ],
  function( C, X, ending )
    if ending then
        return MatrixAlmostVanishingMorphismOrFail( C, X );
    fi;
    return InverseMatrixAlmostVanishingMorphismOrFail( C, X );
end );

BindGlobal( "PERFECT_YONEDA_AR_TRIANGLE", function( C, X, ending )
    local K, delta, T, a, b, d, M, i, p;
    K := CapCategory( X );
    delta := MATRIX_TRIANGLE_BOUNDARY( C, X, ending );
    if IsIdenticalObj( delta, fail ) then
        return fail;
    fi;
    T := StandardExactTriangle( delta );
    if ending then
        T := InverseRotation( InverseRotation( T ) );
        a := T^0;
        b := T^1;
        d := T^2;
    else
        a := T^1;
        b := T^2;
        d := T^0;
    fi;
    M := Range( a );
    if CanCompute( K, "SimplifyObject_IsoToInputObject" ) then
        i := SimplifyObject_IsoToInputObject( M, 1 );
        p := SimplifyObject_IsoFromInputObject( M, 1 );
        a := PreCompose( a, p );
        b := PreCompose( i, b );
    fi;
    if ending then
        return [ a, b, d ];
    fi;
    return [ d, a, b ];
end );

InstallMethod( PerfectYonedaTriangleEndingInOrFail, [ IsCapCategory, IsHomotopyCategoryObject ],
    { C, X } -> PERFECT_YONEDA_AR_TRIANGLE( C, X, true ) );
InstallMethod( PerfectYonedaTriangleStartingInOrFail, [ IsCapCategory, IsHomotopyCategoryObject ],
    { C, X } -> PERFECT_YONEDA_AR_TRIANGLE( C, X, false ) );
InstallMethod( PerfectYonedaAuslanderReitenComponent, [ IsCapCategory, IsHomotopyCategoryObject, IsInt ],
    { C, X, depth } -> AuslanderReitenComponent( X, depth,
        { Y, ending } -> PERFECT_YONEDA_AR_TRIANGLE( C, Y, ending ) ) );

# A symmetric, nonsingular product pairing identifies DA with A
# as a bimodule. Testing coordinate functionals is sufficient for
# truncated polynomial rings. Failure is inconclusive in general.
BindGlobal( "HOMOTOPY_SYMMETRIC_PAIRING", function( v, k )
    local b, m, products, i, rows;
    b := BasisOfExternalHom( v, v );
    m := Length( b );
    products := List( b, f -> List( b, g -> CoefficientsOfMorphism( PreCompose( f, g ) ) ) );
    for i in [ 1 .. m ] do
        rows := List( products, row -> List( row, c -> c[i] ) );
        if rows = TransposedMat( rows ) and RowRankOfMatrix( HomalgMatrix( rows, m, m, k ) ) = m then
            return true;
        fi;
    od;
    return false;
end );

# A string is a list of vertex indices and a parallel list of basis
# indices for its edges. For the inverse use the opposite orientation
# and transpose the resulting resolution back to the original category.
BindGlobal( "HOMOTOPY_BAR_NAKAYAMA", function( A, forward )
    local V, L, K, W, k, indices, hom, strings, level, next, s, j, h, n,
          sign, data, entry, matrix, F, compose, basis, dims, arrows, free;
    k := CommutativeSemiringOfLinearCategory( A );
    if not IsFieldForHomalg( k ) then
        return fail;
    fi;
    V := SetOfObjects( A );
    if Length( V ) = 1 and HOMOTOPY_SYMMETRIC_PAIRING( V[1], k ) then
        return IdentityFunctor( HomotopyCategoryByCochains( AdditiveClosure( A ) ) );
    fi;
    indices := [ 1 .. Length( V ) ];
    if IsEmpty( V ) or not ForAll( V, v -> DimensionOfExternalHom( v, v ) = 1 ) then
        return fail;
    fi;
    L := AdditiveClosure( A );
    K := HomotopyCategoryByCochains( L );
    W := List( V, AsAdditiveClosureObject );
    if forward then
        sign := -1;
        hom := { i, j } -> BasisOfExternalHom( W[i], W[j] );
        basis := { X, j } -> BasisOfExternalHom( X, W[j] );
        compose := PreCompose;
    else
        sign := 1;
        hom := { i, j } -> BasisOfExternalHom( W[j], W[i] );
        basis := { X, j } -> BasisOfExternalHom( W[j], X );
        compose := { f, g } -> PreCompose( g, f );
    fi;
    # For a path algebra the standard two-term bimodule resolution
    # needs only the arrows. The generators span by paths. Counting by
    # first arrow, D = I + G D certifies there are no path relations
    # (a directed cycle would give arbitrarily many paths).
    dims := List( indices, i -> List( indices, j -> Length( hom( i, j ) ) ) );
    arrows := List( indices, i -> List( indices, j ->
        List( Filtered( SetOfGeneratingMorphisms( A ), f ->
            IsEqualForObjects( Source( f ), V[i] ) and IsEqualForObjects( Range( f ), V[j] ) ), AsAdditiveClosureMorphism ) ) );
    if not forward then
        arrows := List( indices, i -> List( indices, j -> arrows[j][i] ) );
    fi;
    free := dims = IdentityMat( Length( V ) ) + List( arrows, row -> List( row, Length ) ) * dims;
    if free then
        hom := { i, j } -> arrows[i][j];
    fi;
    level := List( indices, i -> [ [ i ], [ ] ] );
    strings := ShallowCopy( level );
    while not IsEmpty( level ) do
        next := [ ];
        for s in level do
            for j in indices do
                if Last( s[1] ) <> j then
                    for h in [ 1 .. Length( hom( Last( s[1] ), j ) ) ] do
                        if j in s[1] then
                            return fail;
                        fi;
                        Add( next, [ Concatenation( s[1], [ j ] ), Concatenation( s[2], [ h ] ) ] );
                    od;
                fi;
            od;
        od;
        Append( strings, next );
        if free then
            break;
        fi;
        level := next;
    od;
    n := Length( Last( strings )[2] );
    # A summand in total degree t is indexed by a string and a dual
    # basis vector of Hom(X^i,v_last), with t = i - length(string).
    data := FunctionWithCache( function( X, t )
        local rows, path, i, b, k;
        rows := [ ];
        for path in strings do
            i := t - sign * Length( path[2] );
            if i >= LowerBound( X ) and i <= UpperBound( X ) then
                b := basis( X[i], Last( path[1] ) );
                for k in [ 1 .. Length( b ) ] do
                    Add( rows, rec( v := path[1], e := path[2], i := i, b := b[k], k := k ) );
                od;
            fi;
        od;
        return rows;
    end );
    # Row r to column c in the forward resolution. The vertical
    # differential has sign (-1)^length. Horizontal faces delete the
    # first vertex, compose adjacent factors, or act on the dual basis.
    entry := function( X, f, r, c )
        local v, e, m, id, zero, edge, a, pos, z;
        v := r.v;
        e := r.e;
        m := Length( e );
        if forward then
            zero := ZeroMorphism( V[v[1]], V[c.v[1]] );
        else
            zero := ZeroMorphism( V[c.v[1]], V[v[1]] );
        fi;
        id := IdentityMorphism( V[v[1]] );
        if v = c.v and e = c.e then
            if IsIdenticalObj( f, fail ) then
                return (-1)^m * CoefficientsOfMorphism( compose( X^Minimum( r.i, c.i ), c.b ) )[r.k] * id;
            fi;
            return CoefficientsOfMorphism( compose( f[r.i], c.b ) )[r.k] * id;
        fi;
        if not IsIdenticalObj( f, fail ) or r.i <> c.i or m <> Length( c.e ) + 1 then
            return zero;
        fi;
        edge := i -> hom( v[i], v[i+1] )[e[i]];
        pos := PositionProperty( [ 1 .. m+1 ], i -> not v[i] in c.v );
        if pos = fail or Concatenation( v{[ 1 .. pos-1 ]}, v{[ pos+1 .. m+1 ]} ) <> c.v then
            return zero;
        elif pos = 1 then
            if r.k = c.k and e{[ 2 .. m ]} = c.e then
                return MorphismMatrix( edge( 1 ) )[1][1];
            fi;
        elif pos = m+1 then
            if e{[ 1 .. m-1 ]} = c.e then
                return (-1)^m * CoefficientsOfMorphism( compose( c.b, edge( m ) ) )[r.k] * id;
            fi;
        elif r.k = c.k and e{[ 1 .. pos-2 ]} = c.e{[ 1 .. pos-2 ]}
            and e{[ pos+1 .. m ]} = c.e{[ pos .. m-1 ]} then
            a := compose( edge( pos-1 ), edge( pos ) );
            z := CoefficientsOfMorphism( a );
            if not IsEmpty( z ) then
                return (-1)^(pos-1) * z[c.e[pos-1]] * id;
            fi;
        fi;
        return zero;
    end;
    matrix := function( X, f, S, T, rows, cols )
        local values;
        if IsEmpty( rows ) or IsEmpty( cols ) then
            return ZeroMorphism( S, T );
        fi;
        if forward then
            values := List( rows, r -> List( cols, c -> entry( X, f, r, c ) ) );
        else
            values := List( rows, r -> List( cols, c -> entry( X, f, c, r ) ) );
        fi;
        return AdditiveClosureMorphism( S, values, T );
    end;
    F := CapFunctor( "Normalized bar construction", K, K );
    AddObjectFunction( F, function( X )
        local term;
        term := i -> AdditiveClosureObject( L, List( data( X, i ), r -> V[r.v[1]] ) );
        return CreateComplex( K, [ AsZFunction( term ), AsZFunction( i ->
            matrix( X, fail, term( i ), term( i+1 ), data( X, i ), data( X, i+1 ) ) ),
            LowerBound( X ) + Minimum( 0, sign*n ), UpperBound( X ) + Maximum( 0, sign*n ) ] );
    end );
    AddMorphismFunction( F, { S, f, T } -> CreateComplexMorphism( K, S,
        AsZFunction( i -> matrix( Source( f ), f, S[i], T[i],
            data( Source( f ), i ), data( Range( f ), i ) ) ), T ) );
    return F;
end );

InstallMethod( MatrixNakayamaFunctorOrFail, [ IsFpAlgebroid ],
    A -> HOMOTOPY_BAR_NAKAYAMA( A, true ) );
InstallMethod( InverseMatrixNakayamaFunctorOrFail, [ IsFpAlgebroid ],
    A -> HOMOTOPY_BAR_NAKAYAMA( A, false ) );
