# SPDX-License-Identifier: GPL-2.0-or-later

# Work in the homogeneous external coordinates used by the bar construction.
BindGlobal( "_DG_GRAPH_EXPAND", function ( f )
    local B, c;
    B := BasisOfExternalHom( Source( f ), Range( f ) );
    c := CoefficientsOfMorphism( f );
    return List( Filtered( [1..Length( B )], i -> not IsZero( c[i] ) ), i -> [ c[i], B[i] ] );
end );

BindGlobal( "_DG_GRAPH_HOM", function ( X, Y )
    local B, degrees, slice, d, ch;
    B := BasisOfExternalHom( X, Y );
    degrees := Concatenation( [ 0 ], List( B, DegreeOfHomogeneousMorphismOrFail ) );
    slice := AsZFunction( n -> Filtered( B, b -> DegreeOfHomogeneousMorphismOrFail( b ) = n ) );
    d := AsZFunction( n -> _DG_BAR_MATRIX( slice[n], slice[n+1],
        b -> _DG_GRAPH_EXPAND( DifferentialOfMorphism( b ) ) ) );
    ch := ComplexesCategoryByCochains( _dgcomplexes_PresentationRows );
    return Pair( CreateComplex( ch, ApplyMap( d, Source ), d, Minimum( degrees ), Maximum( degrees ) ), slice );
end );

BindGlobal( "_DG_GRAPH_QUASI_FULL", function ( F, X, Y )
    local A, B, map, phi;
    A := _DG_GRAPH_HOM( X, Y );
    B := _DG_GRAPH_HOM( ApplyFunctor( F, X ), ApplyFunctor( F, Y ) );
    map := AsZFunction( n -> _DG_BAR_MATRIX( A[2][n], B[2][n],
        b -> _DG_GRAPH_EXPAND( ApplyFunctor( F, b ) ) ) );
    phi := CreateComplexMorphism( CapCategory( A[1] ), A[1], map, B[1] );
    return IsWellDefinedForMorphisms( phi ) and IsQuasiIsomorphism( phi );
end );

InstallMethod( IsDgQuasiEquivalenceWithWitnesses, [ IsCapFunctor, IsList ],
  function ( F, witnesses )
    local A, B, images, covers;
    if not HasIsDgFunctor( F ) or not IsDgFunctor( F ) then
        return false;
    fi;
    A := SetOfObjectsOfCategory( SourceOfFunctor( F ) );
    B := SetOfObjectsOfCategory( RangeOfFunctor( F ) );
    images := List( A, X -> ApplyFunctor( F, X ) );
    # Each tuple is [forward, backward, source homotopy, target homotopy].
    covers := function ( Y, t )
        local a, b, X;
        if not IsList( t ) or Length( t ) <> 4 or not ForAll( t, f -> IsCapCategoryMorphism( f )
            and IsIdenticalObj( CapCategory( f ), RangeOfFunctor( F ) ) ) then
            return false;
        fi;
        a := t[1];
        b := t[2];
        X := Source( a );
        return X in images and Range( a ) = Y and Source( b ) = Y and Range( b ) = X
            and ForAll( [ a, b ], f -> IsClosedDgMorphism( f ) and HomogeneousComponentOfMorphism( f, 0 ) = f )
            and ForAll( t{[3,4]}, h -> HomogeneousComponentOfMorphism( h, -1 ) = h )
            and DifferentialOfMorphism( t[3] ) = PreCompose( a, b ) - IdentityMorphism( X )
            and DifferentialOfMorphism( t[4] ) = PreCompose( b, a ) - IdentityMorphism( Y );
    end;
    return ForAll( B, Y -> Y in images or ForAny( witnesses, t -> covers( Y, t ) ) ) and
        ForAll( Cartesian( A, A ), t -> _DG_GRAPH_QUASI_FULL( F, t[1], t[2] ) );
end );

InstallMethodWithCache( DgHochschildGraphMaps, [ IsCapFunctor, IsInt ],
  function ( F, p )
    local A, B, data, image, labels, graph, slice, post, pull, component, map;
    if not HasIsDgFunctor( F ) or not IsDgFunctor( F ) then
        Error( "expected a strict linear DG functor" );
    fi;
    A := SourceOfFunctor( F );
    B := RangeOfFunctor( F );
    data := DgBarData( A, p );
    image := x -> ApplyFunctor( F, x );
    labels := Concatenation( List( data.strings, s ->
        List( BasisOfExternalHom( image( s[1] ), image( s[3] ) ), b -> [ s[1], s[2], b ] ) ) );
    graph := _DG_HH_COMPLEX( data, labels, image );
    slice := AsZFunction( n -> Filtered( labels, t -> _DG_HH_DEGREE( t ) = n ) );
    post := t -> List( _DG_GRAPH_EXPAND( image( t[3] ) ), pair ->
        [ pair[1], [ t[1], t[2], pair[2] ] ] );
    # Evaluate a normalized target cochain on the images of a source
    # string. Identity components never match an interior target letter.
    pull := function ( n, t )
        local terms, s, c, i, a, j;
        terms := [];
        for s in slice[n] do
            if image( s[1] ) = t[1] and s[3] = t[3] and Length( s[2] ) = Length( t[2] ) then
                c := 1;
                for i in [1..Length( s[2] )] do
                    a := image( s[2][i] );
                    j := Position( BasisOfExternalHom( Source( a ), Range( a ) ), t[2][i] );
                    if j = fail then
                        c := 0;
                        break;
                    fi;
                    c := c * CoefficientsOfMorphism( a )[j];
                od;
                if not IsZero( c ) then
                    Add( terms, [ c, s ] );
                fi;
            fi;
        od;
        return terms;
    end;
    component := { C, n, action } -> _DG_BAR_MATRIX( DgHochschildBasisLabels( C, p, n ), slice[n], action );
    map := { C, d } -> CreateComplexMorphism( CapCategory( graph ), DgHochschildCochains( C, p ), d, graph );
    return Pair( map( A, AsZFunction( n -> component( A, n, post ) ) ),
        map( B, AsZFunction( n -> component( B, n, t -> pull( n, t ) ) ) ) );
end );

InstallMethod( DgHochschildTransportAtOrFail, [ IsCapFunctor, IsInt, IsInt, IsList ],
  function ( F, p, n, witnesses )
    local maps;
    if not IsDgQuasiEquivalenceWithWitnesses( F, witnesses ) or
       ForAny( [ SourceOfFunctor( F ), RangeOfFunctor( F ) ],
        C -> DgHochschildCohomologyAtOrFail( C, p, n ) = fail ) then
        return fail;
    fi;
    maps := List( DgHochschildGraphMaps( F, p ), f -> CohomologyFunctorialAt( f, n ) );
    if not ForAll( maps, IsIsomorphism ) then
        return fail;
    fi;
    return PreCompose( maps[1], InverseForMorphisms( maps[2] ) );
end );

InstallMethodWithCache( DgHochschildTransportAtOrFail, [ IsCapFunctor, IsInt, IsInt ],
    { F, p, n } -> DgHochschildTransportAtOrFail( F, p, n, [] ) );

InstallMethod( DgHochschildTransportCocycleOrFail,
    [ IsCapFunctor, IsInt, IsInt, IsCapCategoryMorphism ],
    { F, p, n, f } -> DgHochschildTransportCocycleOrFail( F, p, n, f, [] ) );

InstallMethod( DgHochschildTransportCocycleOrFail,
    [ IsCapFunctor, IsInt, IsInt, IsCapCategoryMorphism, IsList ],
  function ( F, p, n, f, witnesses )
    local phi, x, maps, K, g, difference, h;
    phi := DgHochschildTransportAtOrFail( F, p, n, witnesses );
    if phi = fail then
        return fail;
    fi;
    x := DgHochschildClassOrFail( SourceOfFunctor( F ), p, n, f );
    if x = fail then
        return fail;
    fi;
    maps := DgHochschildGraphMaps( F, p );
    K := Source( maps[2] );
    g := PreCompose( Lift( PreCompose( x, phi ), _DG_HH_PROJECTION( K, n ) ), CocyclesEmbeddingAt( K, n ) );
    difference := PreCompose( f, maps[1][n] ) - PreCompose( g, maps[2][n] );
    h := DgHochschildPrimitiveOrFail( Range( maps[1] ), n, difference );
    if h = fail then
        return fail;
    fi;
    return Pair( g, h );
end );

InstallMethod( DgH0ProjectionFunctorOrFail, [ IsCapCategory and IsDgCategory ],
  function ( C )
    local objects, hom, U, quotients, project, basis, bases;
    if not CanCompute( C, "SetOfObjectsOfCategory" ) or not CanCompute( C, "BasisOfExternalHom" )
       or not CanCompute( C, "CoefficientsOfMorphism" ) or not IsIdenticalObj(
        CommutativeSemiringOfLinearCategory( C ), _dgcomplexes_PresentationField ) then
        return fail;
    fi;
    objects := SetOfObjectsOfCategory( C );
    if IsEmpty( objects ) or ForAny( _DG_MODULE_ARROWS( objects ),
        f -> DegreeOfHomogeneousMorphismOrFail( f ) > 0 ) then
        return fail;
    fi;
    hom := List( objects, X -> List( objects, Y -> _DG_GRAPH_HOM( X, Y ) ) );
    if ForAny( Concatenation( hom ), t -> ForAny( CohomologySupport( t[1] ), n -> n <> 0 ) ) then
        return fail;
    fi;
    U := CategoryOfRowsObject( _dgcomplexes_PresentationRows, 1 );
    quotients := List( hom, row -> List( row, t -> CokernelProjection( t[1]^(-1) ) ) );
    project := function ( f )
        local i, j, q, v;
        i := Position( objects, Source( f ) );
        j := Position( objects, Range( f ) );
        q := quotients[i][j];
        v := CoefficientsOfMorphism( f ){_DG_YONEDA_INDICES( Source( f ), Range( f ), 0 )};
        return CoefficientsOfMorphism( PreCompose( LinearCombinationOfMorphisms(
            _dgcomplexes_PresentationRows, U, v, BasisOfExternalHom( U, Source( q ) ), Source( q ) ), q ) );
    end;
    if ForAny( objects, X -> ForAll( project( IdentityMorphism( X ) ), IsZero ) ) then
        return fail;
    fi;
    basis := function ( i, j )
        local q, lifts, e, pivot;
        q := quotients[i][j];
        lifts := List( BasisOfExternalHom( U, Range( q ) ), v -> LinearCombinationOfMorphisms(
            C, objects[i], CoefficientsOfMorphism( Lift( v, q ) ),
            hom[i][j][2][0], objects[j] ) );
        if i = j then
            e := IdentityMorphism( objects[i] );
            pivot := PositionProperty( project( e ), r -> not IsZero( r ) );
            return Concatenation( [ e ], lifts{Difference( [1..Length( lifts )], [ pivot ] )} );
        fi;
        return lifts;
    end;
    bases := List( [1..Length( objects )], i -> List( [1..Length( objects )], j -> basis( i, j ) ) );
    return _DG_COORDINATE_BLOCK( "Ordinary degree-zero category", objects, bases, project, true );
end );

InstallMethod( DgOrdinaryTiltingComparisonAtOrFail, [ IsDgTiltingBlockCategory, IsInt, IsInt ],
  function ( C, p, n )
    local first, projection, second;
    first := DgTiltingComparisonAtOrFail( C, p, n );
    if first = fail then
        return fail;
    fi;
    projection := DgH0ProjectionFunctorOrFail( SourceOfFunctor( DgTiltingEmbeddings( C )[2] ) );
    if projection = fail then
        return fail;
    fi;
    second := DgHochschildTransportAtOrFail( projection, p, n );
    if second = fail then
        return fail;
    fi;
    return PreCompose( first, second );
end );
