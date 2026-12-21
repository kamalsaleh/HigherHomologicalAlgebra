# SPDX-License-Identifier: GPL-2.0-or-later

BindGlobal( "_DG_BAR_DEGREE", w -> Sum( w, DegreeOfHomogeneousMorphismOrFail ) );
BindGlobal( "_DG_BAR_TOTAL", w -> _DG_BAR_DEGREE( w ) - Length( w ) + 2 );

# A normalized string is [initial vertex, interior letters, final vertex].
InstallMethodWithCache( DgBarData, [ IsCapCategory, IsInt ],
  function ( C, p )
    local vertices, arrows, letters, strings, layer, extend, i, degree, weights;
    if p < 0 then
        Error( "expected a nonnegative bar length" );
    fi;
    RightDgModules( C );
    vertices := SetOfObjectsOfCategory( C );
    arrows := _DG_MODULE_ARROWS( vertices );
    if not ForAll( vertices, X -> IdentityMorphism( X ) in BasisOfExternalHom( X, X ) ) then
        Error( "the normalized bar basis must contain each vertex identity" );
    fi;
    letters := Filtered( arrows, a -> Source( a ) <> Range( a ) or a <> IdentityMorphism( Source( a ) ) );
    extend := s -> List( Filtered( letters, a -> Source( a ) = s[3] ),
        a -> [ s[1], Concatenation( s[2], [ a ] ), Range( a ) ] );
    layer := List( vertices, X -> [ X, [], X ] );
    strings := [];
    for i in [0..p] do
        Append( strings, layer );
        layer := Concatenation( List( layer, extend ) );
        if IsEmpty( layer ) then
            break;
        fi;
    od;
    # Vertex weights telescope on every string and on its output, so
    # these adjusted degrees give exactly the same total cochain degree.
    degree := DegreeOfHomogeneousMorphismOrFail;
    if HasDgBarVertexWeights( C ) then
        weights := DgBarVertexWeights( C );
        degree := a -> DegreeOfHomogeneousMorphismOrFail( a ) +
            weights[Position( vertices, Source( a ) )] - weights[Position( vertices, Range( a ) )];
    fi;
    return rec( strings := strings, complete := IsEmpty( layer ),
        nonpositive := ForAll( letters, a -> degree( a ) <= 0 ),
        minimum := Minimum( Concatenation( [ 0 ], List( arrows, degree ) ) ) );
end );

# Expand a single tensor slot. Interior identity terms vanish in the
# normalized quotient. The outer two positions are unrestricted.
BindGlobal( "_DG_BAR_REPLACE", function ( w, i, count, f, sign )
    local B, c, indices, term;
    B := BasisOfExternalHom( Source( f ), Range( f ) );
    c := CoefficientsOfMorphism( f );
    indices := Filtered( [1..Length( B )], j -> not IsZero( c[j] ) and
        ( i = 1 or i+count-1 = Length( w ) or Source( f ) <> Range( f )
          or B[j] <> IdentityMorphism( Source( f ) ) ) );
    term := j -> [ sign*c[j], Concatenation( w{[1..i-1]}, [ B[j] ], w{[i+count..Length( w )]} ) ];
    return List( indices, term );
end );

# Total differential (-1)^p d_internal + sum_i (-1)^i face_i.
BindGlobal( "_DG_BAR_DIFFERENTIAL", function ( w )
    local terms, sign, i;
    terms := [];
    sign := (-1)^Length( w );
    for i in [1..Length( w )] do
        Append( terms, _DG_BAR_REPLACE( w, i, 1, DifferentialOfMorphism( w[i] ), sign ) );
        sign := sign * (-1)^DegreeOfHomogeneousMorphismOrFail( w[i] );
        if Length( w ) > 2 and i < Length( w ) then
            Append( terms, _DG_BAR_REPLACE( w, i, 2, PreCompose( w[i], w[i+1] ), (-1)^(i-1) ) );
        fi;
    od;
    return terms;
end );

BindGlobal( "_DG_BAR_MATRIX", function ( rows, cols, terms )
    local V, row;
    V := _dgcomplexes_PresentationRows;
    if IsEmpty( rows ) or IsEmpty( cols ) then
        return ZeroMorphism( CategoryOfRowsObject( V, Length( rows ) ),
            CategoryOfRowsObject( V, Length( cols ) ) );
    fi;
    row := function ( w )
        local v, t, j;
        v := ListWithIdenticalEntries( Length( cols ), 0 );
        for t in terms( w ) do
            j := Position( cols, t[2] );
            v[j] := v[j] + t[1];
        od;
        return v;
    end;
    return AsCategoryOfRowsMorphism( HomalgMatrix( List( rows, row ),
        Length( rows ), Length( cols ), _dgcomplexes_PresentationField ), V );
end );

BindGlobal( "_DG_BAR_WORDS", function ( data, X, Y )
    return Concatenation( List( data.strings, s -> List( Cartesian(
        BasisOfExternalHom( X, s[1] ), BasisOfExternalHom( s[3], Y ) ),
        ends -> Concatenation( [ ends[1] ], s[2], [ ends[2] ] ) ) ) );
end );

BindGlobal( "_DG_BAR_SLICE", { words, n } -> Filtered( words, w -> _DG_BAR_TOTAL( w ) = n ) );

InstallMethodWithCache( DgBarResolution, [ IsCapCategory, IsInt ],
  function ( C, p )
    local data, R, T, F, words, value, action;
    data := DgBarData( C, p );
    R := DgBimodules( C, C );
    T := DgModuleValueCategory( R );
    words := pair -> _DG_BIMODULE_VALUE( { X, Y } -> _DG_BAR_WORDS( data, X, Y ), pair );
    value := function ( pair )
        local W, degrees, d;
        W := words( pair );
        degrees := Concatenation( [ 0 ], List( W, _DG_BAR_TOTAL ) );
        d := AsZFunction( n -> (-1)^(n+1) * _DG_BAR_MATRIX( _DG_BAR_SLICE( W, n ),
            _DG_BAR_SLICE( W, n+1 ), _DG_BAR_DIFFERENTIAL ) );
        return ObjectConstructor( T, DgCochainComplex( UnderlyingCategory( T ), d,
            Minimum( degrees ), Maximum( degrees ) ) );
    end;
    action := function ( U, f, V )
        local src, dst, pure;
        src := words( Source( f ) );
        dst := words( Range( f ) );
        pure := function ( op, b )
            local a, i, n, image, maps;
            a := DgOpposite( op );
            i := DegreeOfHomogeneousMorphismOrFail( a );
            n := i + DegreeOfHomogeneousMorphismOrFail( b );
            image := function ( w )
                local left;
                left := _DG_BAR_REPLACE( w, 1, 1, PreCompose( a, w[1] ), (-1)^(i*_DG_BAR_DEGREE( w )) );
                return Concatenation( List( left, t -> _DG_BAR_REPLACE( t[2], Length( w ), 1,
                    PreCompose( Last( w ), b ), t[1] ) ) );
            end;
            maps := AsZFunction( q -> _DG_BAR_MATRIX( _DG_BAR_SLICE( src, q ),
                _DG_BAR_SLICE( dst, q+n ), image ) );
            return TotalDgMorphism( U, [ DgCochainComplexMorphism( ObjectDatum( U ), ObjectDatum( V ), n, maps ) ], V );
        end;
        return _DG_TENSOR_EXTEND( U, V, f, pure );
    end;
    F := CapFunctor( "Normalized DG bar stage", DgEnvelopingCategory( C ), T );
    AddObjectFunction( F, value );
    AddMorphismFunction( F, action );
    SetIsDgFunctor( F, true );
    return ObjectConstructor( R, F );
end );

InstallMethodWithCache( DgBarAugmentation, [ IsCapCategory, IsInt ],
  function ( C, p )
    local data, B, M, component;
    data := DgBarData( C, p );
    B := DgBarResolution( C, p );
    M := DiagonalDgBimodule( C );
    component := function ( X, Y )
        local U, V, W, multiply, maps;
        U := DgBimoduleAt( B, X, Y );
        V := DgBimoduleAt( M, X, Y );
        W := _DG_BAR_WORDS( data, X, Y );
        multiply := function ( w )
            if Length( w ) > 2 then
                return [];
            fi;
            return _DG_BAR_REPLACE( w, 1, 2, PreCompose( w[1], w[2] ), 1 );
        end;
        maps := AsZFunction( q -> _DG_BAR_MATRIX( _DG_BAR_SLICE( W, q ),
            List( BasisOfExternalHom( X, Y ){_DG_YONEDA_INDICES( X, Y, q )}, f -> [ f ] ), multiply ) );
        return TotalDgMorphism( U, [ DgCochainComplexMorphism( ObjectDatum( U ), ObjectDatum( V ), 0, maps ) ], V );
    end;
    return MorphismConstructor( B, List( SetOfObjectsOfCategory( UnderlyingCategory( CapCategory( B ) ) ),
        X -> _DG_BIMODULE_VALUE( component, DgOpposite( X ) ) ), M );
end );

BindGlobal( "_DG_HH_DEGREE", t -> Length( t[2] ) - _DG_BAR_DEGREE( t[2] ) +
    DegreeOfHomogeneousMorphismOrFail( t[3] ) );

BindGlobal( "_DG_HH_LABELS", data -> Concatenation( List( data.strings, s ->
    List( BasisOfExternalHom( s[1], s[3] ), b -> [ s[1], s[2], b ] ) ) ) );

InstallMethodWithCache( DgHochschildBasisLabels, [ IsCapCategory, IsInt, IsInt ],
    { C, p, n } -> Filtered( _DG_HH_LABELS( DgBarData( C, p ) ), t -> _DG_HH_DEGREE( t ) = n ) );

# Evaluate d phi - (-1)^n phi d_bar on free generators. Moving a
# left coefficient past a cochain of internal degree n-p costs a sign.
BindGlobal( "_DG_HH_DIFFERENTIAL", function ( data, rows, cols, n, action )
    local vertices, number, key, words, inputs, columns, i, s, t, k, pair, w, terms;
    # A nonempty string determines its source. For empty strings the
    # vertex is essential. Number letters locally within each Hom basis.
    vertices := List( Filtered( data.strings, s -> IsEmpty( s[2] ) ), s -> s[1] );
    number := a -> [ Position( vertices, Range( a ) ),
        Position( BasisOfExternalHom( Source( a ), Range( a ) ), a ) ];
    key := { X, word } -> [ Position( vertices, X ), List( word, number ) ];
    words := Set( data.strings, s -> key( s[1], s[2] ) );
    inputs := List( words, w -> [] );
    columns := List( words, w -> [] );
    for i in [1..Length( cols )] do
        t := cols[i];
        k := Position( words, key( t[1], t[2] ) );
        columns[k][Position( BasisOfExternalHom( Source( t[3] ), Range( t[3] ) ), t[3] )] := i;
    od;
    for s in data.strings do
        if not IsEmpty( columns[Position( words, key( s[1], s[2] ) )] ) then
            for pair in _DG_BAR_DIFFERENTIAL( Concatenation(
                [ IdentityMorphism( s[1] ) ], s[2], [ IdentityMorphism( s[3] ) ] ) ) do
                w := pair[2];
                k := Position( words, key( Range( w[1] ), w{[2..Length( w )-1]} ) );
                Add( inputs[k], [ s, pair[1], w[1], Last( w ) ] );
            od;
        fi;
    od;
    terms := function ( t )
        local result, expand, k, pair, a, sign, output;
        result := [];
        expand := function ( X, word, f, scalar )
            local B, c, j, indices;
            indices := columns[Position( words, key( X, word ) )];
            B := BasisOfExternalHom( Source( f ), Range( f ) );
            c := CoefficientsOfMorphism( f );
            for j in [1..Length( B )] do
                if not IsZero( c[j] ) then
                    Add( result, [ scalar*c[j], indices[j] ] );
                fi;
            od;
        end;
        expand( t[1], t[2], DifferentialOfMorphism( t[3] ), 1 );
        k := Position( words, key( t[1], t[2] ) );
        for pair in inputs[k] do
            a := pair[3];
            sign := (-1)^(n+1+(n-Length( t[2] ))*DegreeOfHomogeneousMorphismOrFail( a ));
            output := PreCompose( PreCompose( action( a ), t[3] ), action( pair[4] ) );
            expand( pair[1][1], pair[1][2], output, sign*pair[2] );
        od;
        return result;
    end;
    return _DG_BAR_MATRIX( rows, [1..Length( cols )], terms );
end );

BindGlobal( "_DG_HH_COMPLEX", function ( data, labels, action )
    local degrees, slice, d, ch;
    degrees := Concatenation( [ 0 ], List( labels, _DG_HH_DEGREE ) );
    slice := AsZFunction( n -> Filtered( labels, t -> _DG_HH_DEGREE( t ) = n ) );
    d := AsZFunction( n -> _DG_HH_DIFFERENTIAL( data, slice[n], slice[n+1], n, action ) );
    ch := ComplexesCategoryByCochains( _dgcomplexes_PresentationRows );
    return CreateComplex( ch, ApplyMap( d, Source ), d, Minimum( degrees ), Maximum( degrees ) );
end );

InstallMethodWithCache( DgHochschildCochains, [ IsCapCategory, IsInt ],
  function ( C, p )
    local data;
    data := DgBarData( C, p );
    return _DG_HH_COMPLEX( data, _DG_HH_LABELS( data ), IdFunc );
end );

InstallMethod( DgHochschildCohomologyAtOrFail, [ IsCapCategory, IsInt, IsInt ],
  function ( C, p, n )
    local data;
    data := DgBarData( C, p );
    if not data.complete and not ( data.nonpositive and p+1+data.minimum > n+1 ) then
        return fail;
    fi;
    return CohomologyAt( DgHochschildCochains( C, p ), n );
end );

BindGlobal( "_DG_HH_PROJECTION", { K, n } ->
    CokernelProjection( LiftAlongMonomorphism( CocyclesEmbeddingAt( K, n ), CoboundariesEmbeddingAt( K, n ) ) ) );

InstallMethod( DgHochschildRepresentativesOrFail, [ IsCapCategory, IsInt, IsInt ],
  function ( C, p, n )
    local H, K, Z, projection, unit;
    H := DgHochschildCohomologyAtOrFail( C, p, n );
    if H = fail then
        return fail;
    fi;
    K := DgHochschildCochains( C, p );
    Z := CocyclesEmbeddingAt( K, n );
    projection := _DG_HH_PROJECTION( K, n );
    unit := CategoryOfRowsObject( _dgcomplexes_PresentationRows, 1 );
    return List( BasisOfExternalHom( unit, H ), b -> PreCompose( Lift( b, projection ), Z ) );
end );

InstallMethod( DgHochschildPrimitiveOrFail, [ IsCochainComplex, IsInt, IsCapCategoryMorphism ],
    { K, n, f } -> LiftOrFail( f, K^(n-1) ) );

InstallMethodWithCache( DgBarInclusion, [ IsCapCategory, IsInt ],
  function ( C, p )
    local B, N, component;
    B := DgBarResolution( C, p );
    N := DgBarResolution( C, p+1 );
    component := function ( X, Y )
        local U, V, W, Z, maps;
        U := DgBimoduleAt( B, X, Y );
        V := DgBimoduleAt( N, X, Y );
        W := _DG_BAR_WORDS( DgBarData( C, p ), X, Y );
        Z := _DG_BAR_WORDS( DgBarData( C, p+1 ), X, Y );
        maps := AsZFunction( q -> _DG_BAR_MATRIX( _DG_BAR_SLICE( W, q ),
            _DG_BAR_SLICE( Z, q ), w -> [ [ 1, w ] ] ) );
        return TotalDgMorphism( U, [ DgCochainComplexMorphism( ObjectDatum( U ), ObjectDatum( V ), 0, maps ) ], V );
    end;
    return MorphismConstructor( B, List( SetOfObjectsOfCategory( UnderlyingCategory( CapCategory( B ) ) ),
        X -> _DG_BIMODULE_VALUE( component, DgOpposite( X ) ) ), N );
end );

InstallMethod( DgBarContraction, [ IsCapCategoryObject, IsCapCategoryObject, IsInt ],
  function ( X, Y, p )
    local C, U, V, H, W, Z, e, insert, section, homotopy;
    C := CapCategory( X );
    U := DgBimoduleAt( DgBarResolution( C, p ), X, Y );
    V := DgBimoduleAt( DgBarResolution( C, p+1 ), X, Y );
    H := DgBimoduleAt( DiagonalDgBimodule( C ), X, Y );
    W := _DG_BAR_WORDS( DgBarData( C, p ), X, Y );
    Z := _DG_BAR_WORDS( DgBarData( C, p+1 ), X, Y );
    e := IdentityMorphism( X );
    insert := function ( w )
        if w[1] = e then
            return [];
        fi;
        return [ [ (-1)^_DG_BAR_TOTAL( w ), Concatenation( [ e ], w ) ] ];
    end;
    section := AsZFunction( q -> _DG_BAR_MATRIX(
        BasisOfExternalHom( X, Y ){_DG_YONEDA_INDICES( X, Y, q )},
        _DG_BAR_SLICE( Z, q ), f -> [ [ 1, [ e, f ] ] ] ) );
    homotopy := AsZFunction( q -> _DG_BAR_MATRIX( _DG_BAR_SLICE( W, q ),
        _DG_BAR_SLICE( Z, q-1 ), insert ) );
    return Pair( TotalDgMorphism( H, [ DgCochainComplexMorphism( ObjectDatum( H ), ObjectDatum( V ), 0, section ) ], V ),
        TotalDgMorphism( U, [ DgCochainComplexMorphism( ObjectDatum( U ), ObjectDatum( V ), -1, homotopy ) ], V ) );
end );

InstallMethod( DgHochschildBimoduleMap, [ IsCapCategory, IsInt, IsInt, IsCapCategoryMorphism ],
  function ( C, p, n, f )
    local B, M, labels, c, evaluate, component;
    B := DgBarResolution( C, p );
    M := DiagonalDgBimodule( C );
    if Source( f ) <> CategoryOfRowsObject( _dgcomplexes_PresentationRows, 1 ) or
       Range( f ) <> DgHochschildCochains( C, p )[n] then
        Error( "expected a row element of the indicated cochain degree" );
    fi;
    labels := DgHochschildBasisLabels( C, p, n );
    c := CoefficientsOfMorphism( f );
    evaluate := function ( w )
        local a, inner, sign, terms, i, output;
        a := w[1];
        inner := w{[2..Length( w )-1]};
        sign := (-1)^(n*_DG_BAR_TOTAL( w ) + (n-Length( inner ))*DegreeOfHomogeneousMorphismOrFail( a ));
        terms := [];
        for i in [1..Length( labels )] do
            if not IsZero( c[i] ) and labels[i][1] = Range( a ) and labels[i][2] = inner then
                output := PreCompose( PreCompose( a, labels[i][3] ), Last( w ) );
                Append( terms, _DG_BAR_REPLACE( w, 1, Length( w ), output, sign*c[i] ) );
            fi;
        od;
        return terms;
    end;
    component := function ( X, Y )
        local U, V, W, maps;
        U := DgBimoduleAt( B, X, Y );
        V := DgBimoduleAt( M, X, Y );
        W := _DG_BAR_WORDS( DgBarData( C, p ), X, Y );
        maps := AsZFunction( q -> _DG_BAR_MATRIX( _DG_BAR_SLICE( W, q ),
            List( BasisOfExternalHom( X, Y ){_DG_YONEDA_INDICES( X, Y, q+n )}, g -> [ g ] ), evaluate ) );
        return TotalDgMorphism( U, [ DgCochainComplexMorphism( ObjectDatum( U ), ObjectDatum( V ), n, maps ) ], V );
    end;
    return MorphismConstructor( B, List( SetOfObjectsOfCategory( UnderlyingCategory( CapCategory( B ) ) ),
        X -> _DG_BIMODULE_VALUE( component, DgOpposite( X ) ) ), M );
end );
