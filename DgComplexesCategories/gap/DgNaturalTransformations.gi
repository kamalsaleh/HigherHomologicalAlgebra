# SPDX-License-Identifier: GPL-2.0-or-later

BindGlobal( "_dgcomplexes_ComponentHoms", function ( F, G )
    return List( SetOfObjects( SourceOfFunctor( F ) ),
        X -> HomStructure( ApplyFunctor( F, X ), ApplyFunctor( G, X ) ) );
end );

InstallMethodWithCache( EmbeddingOfDgNaturalTransformations, [ IsDgFunctorObject, IsDgFunctorObject ],
  function ( A, B )
    local F, G, S, vertices, arrows, blocks, ch, lo, hi, sums, inclusion, diffs, ambient, nat;
    if not IsIdenticalObj( CapCategory( A ), CapCategory( B ) ) then
        Error( "expected parallel DG functors" );
    fi;
    F := ObjectDatum( A );
    G := ObjectDatum( B );
    S := SourceOfFunctor( F );
    vertices := SetOfObjects( S );
    arrows := GeneratingDgMorphisms( S );
    # Graded naturality must hold on the entire graded generating set.
    arrows := Concatenation( arrows, List( arrows, Differential ) );
    blocks := _dgcomplexes_ComponentHoms( F, G );
    ch := CapCategory( AsCochainComplex( blocks[1] ) );
    lo := Minimum( List( blocks, LowerBoundOfDgComplex ) );
    hi := Maximum( List( blocks, UpperBoundOfDgComplex ) );
    sums := AsZFunction( n -> List( blocks, H -> H[n] ) );
    inclusion := AsZFunction( function ( n )
        local projection, equation;
        if IsEmpty( arrows ) then
            return IdentityMorphism( DirectSum( sums[n] ) );
        fi;
        projection := X -> ProjectionInFactorOfDirectSum( sums[n], Position( vertices, X ) );
        equation := function ( a )
            local X, Y, left, right;
            X := Source( a );
            Y := Range( a );
            left := HomStructure( ApplyFunctor( F, a ), IdentityMorphism( ApplyFunctor( G, Y ) ) );
            right := HomStructure( IdentityMorphism( ApplyFunctor( F, X ) ), ApplyFunctor( G, a ) );
            return PreCompose( projection( Y ), left[n] ) -
                (-1)^(n * DegreeOfDgComplexMorphism( a )) * PreCompose( projection( X ), right[n] );
        end;
        return KernelEmbedding( UniversalMorphismIntoDirectSum( List( arrows, equation ) ) );
    end );
    diffs := AsZFunction( n -> DirectSumFunctorial( List( blocks, H -> H^n ) ) );
    ambient := CreateComplex( ch, ApplyMap( sums, DirectSum ), diffs, lo, hi );
    nat := CreateComplex( ch, ApplyMap( inclusion, Source ), AsZFunction( n ->
        LiftAlongMonomorphism( inclusion[n+1], PreCompose( inclusion[n], diffs[n] ) ) ), lo, hi );
    return CreateComplexMorphism( ch, nat, inclusion, ambient );
end );

BindGlobal( "_dgcomplexes_ComponentVector", components ->
    UniversalMorphismIntoDirectSum( List( components, f -> HomStructure( f )[0] ) ) );

BindGlobal( "_dgcomplexes_InstallTransformationHom", function ( C, T )
    SetRangeCategoryOfHomomorphismStructure( C, RangeCategoryOfHomomorphismStructure( T ) );
    SetIsEquippedWithHomomorphismStructure( C, true );
    AddDistinguishedObjectOfHomomorphismStructure( C, C -> DistinguishedObjectOfHomomorphismStructure( T ) );
    AddHomomorphismStructureOnObjects( C, { C, F, G } ->
        AsDgCochainComplex( Source( EmbeddingOfDgNaturalTransformations( F, G ) ) ) );
    AddInterpretMorphismAsMorphismFromDistinguishedObjectToHomomorphismStructureWithGivenObjects( C,
      function ( C, unit, eta, H )
        local n, inc;
        n := DegreeOfDgComplexMorphism( eta );
        inc := EmbeddingOfDgNaturalTransformations( Source( eta ), Range( eta ) );
        return DgCochainComplexMorphism( unit, H, n,
            [ LiftAlongMonomorphism( inc[n], _dgcomplexes_ComponentVector( Morphisms( eta ) ) ) ], 0 );
    end );
    AddInterpretMorphismFromDistinguishedObjectToHomomorphismStructureAsMorphism( C,
      function ( C, A, B, v )
        local F, G, vertices, blocks, n, terms, vector, components;
        F := ObjectDatum( A );
        G := ObjectDatum( B );
        vertices := SetOfObjects( SourceOfFunctor( F ) );
        blocks := _dgcomplexes_ComponentHoms( F, G );
        n := DegreeOfDgComplexMorphism( v );
        terms := List( blocks, H -> H[n] );
        vector := PreCompose( v[0], EmbeddingOfDgNaturalTransformations( A, B )[n] );
        components := List( [1..Length( vertices )], i ->
            HomStructure( ApplyFunctor( F, vertices[i] ), ApplyFunctor( G, vertices[i] ),
                DgCochainComplexMorphism( Source( v ), blocks[i], n,
                    [ PreCompose( vector, ProjectionInFactorOfDirectSum( terms, i ) ) ], 0 ) ) );
        return MorphismConstructor( C, A, Pair( n, components ), B );
    end );
    AddHomomorphismStructureOnMorphismsWithGivenObjects( C,
      function ( C, H, a, b, K )
        local inc, out, d, actions;
        inc := EmbeddingOfDgNaturalTransformations( Range( a ), Source( b ) );
        out := EmbeddingOfDgNaturalTransformations( Source( a ), Range( b ) );
        d := DegreeOfDgComplexMorphism( a ) + DegreeOfDgComplexMorphism( b );
        actions := ListN( Morphisms( a ), Morphisms( b ), HomStructure );
        return DgCochainComplexMorphism( H, K, d, AsZFunction( n ->
            LiftAlongMonomorphism( out[n+d], PreCompose( inc[n],
                DirectSumFunctorial( List( actions, action -> action[n] ) ) ) ) ) );
    end );
end );

InstallMethodWithCache( DgFunctorCategory, [ IsGeneratedDgSubcategory, IsGeneratedDgSubcategory ],
  function ( S, T )
    local C, vertices, indices, equal;
    if not HasDgPresentationData( S ) or not IsIdenticalObj(
        RangeCategoryOfHomomorphismStructure( S ), RangeCategoryOfHomomorphismStructure( T ) ) then
        Error( "expected a presented source and a shared Hom range" );
    fi;
    C := CreateCapCategory( "DG functor category", IsDgFunctorCategory, IsDgFunctorObject,
        IsDgNaturalTransformation, IsCapCategoryTwoCell );
    vertices := SetOfObjects( S );
    indices := [1..Length( vertices )];
    SetUnderlyingCategory( C, T );
    AddObjectConstructor( C, { C, F } -> CreateCapCategoryObjectWithAttributes( C, UnderlyingCell, F ) );
    AddObjectDatum( C, { C, A } -> UnderlyingCell( A ) );
    AddIsWellDefinedForObjects( C, { C, A } -> IsCapFunctor( ObjectDatum( A ) ) and
        HasDgFunctorHomMaps( ObjectDatum( A ) ) and IsIdenticalObj( SourceOfFunctor( ObjectDatum( A ) ), S )
        and IsIdenticalObj( RangeOfFunctor( ObjectDatum( A ) ), T ) );
    AddIsEqualForObjects( C, function ( C, A, B )
        local F, G;
        F := ObjectDatum( A );
        G := ObjectDatum( B );
        return ForAll( vertices, X -> ApplyFunctor( F, X ) = ApplyFunctor( G, X ) ) and
            ForAll( GeneratingDgMorphisms( S ), a -> ApplyFunctor( F, a ) = ApplyFunctor( G, a ) );
    end );
    AddMorphismConstructor( C, { C, A, data, B } -> CreateCapCategoryMorphismWithAttributes( C, A, B,
        DegreeOfDgComplexMorphism, data[1], Morphisms, Immutable( ShallowCopy( data[2] ) ),
        LowerBoundOfDgComplexMorphism, 1, UpperBoundOfDgComplexMorphism, Length( vertices ) ) );
    AddMorphismDatum( C, { C, eta } -> Pair( DegreeOfDgComplexMorphism( eta ), Morphisms( eta ) ) );
    equal := { C, a, b } -> DegreeOfDgComplexMorphism( a ) = DegreeOfDgComplexMorphism( b ) and
        ForAll( indices, i -> a[i] = b[i] );
    AddIsEqualForMorphisms( C, equal );
    AddIsCongruentForMorphisms( C, equal );
    AddIsWellDefinedForMorphisms( C, function ( C, eta )
        local F, G, n, parts, inc;
        F := ObjectDatum( Source( eta ) );
        G := ObjectDatum( Range( eta ) );
        n := DegreeOfDgComplexMorphism( eta );
        parts := Morphisms( eta );
        if not IsInt( n ) or not IsDenseList( parts ) or Length( parts ) <> Length( vertices ) or
            not ForAll( indices, i -> IsGeneratedDgMorphism( parts[i] ) and
                IsIdenticalObj( CapCategory( parts[i] ), T ) and DegreeOfDgComplexMorphism( parts[i] ) = n and
                Source( parts[i] ) = ApplyFunctor( F, vertices[i] ) and Range( parts[i] ) = ApplyFunctor( G, vertices[i] )
                and IsWellDefinedForMorphisms( parts[i] ) ) then
            return false;
        fi;
        inc := EmbeddingOfDgNaturalTransformations( Source( eta ), Range( eta ) );
        return IsLiftable( _dgcomplexes_ComponentVector( parts ), inc[n] );
    end );
    AddIdentityMorphism( C, { C, A } -> MorphismConstructor( C, A, Pair( 0,
        List( vertices, X -> IdentityMorphism( ApplyFunctor( ObjectDatum( A ), X ) ) ) ), A ) );
    AddPreCompose( C, { C, a, b } -> MorphismConstructor( C, Source( a ),
        Pair( DegreeOfDgComplexMorphism( a ) + DegreeOfDgComplexMorphism( b ),
            ListN( Morphisms( a ), Morphisms( b ), PreCompose ) ), Range( b ) ) );
    _dgcomplexes_InstallTransformationHom( C, T );
    Finalize( C );
    return C;
end );

InstallMethod( DgFunctorObject, [ IsCapFunctor ], function ( F )
    if not HasDgFunctorHomMaps( F ) then
        Error( "expected a DG functor by images" );
    fi;
    return ObjectConstructor( DgFunctorCategory( SourceOfFunctor( F ), RangeOfFunctor( F ) ), F );
end );

InstallMethod( DgNaturalTransformationOrFail, [ IsDgFunctorObject, IsDgFunctorObject, IsInt, IsList ],
  function ( F, G, n, parts )
    local eta;
    if not IsIdenticalObj( CapCategory( F ), CapCategory( G ) ) then
        return fail;
    fi;
    eta := MorphismConstructor( F, Pair( n, parts ), G );
    if not IsWellDefinedForMorphisms( eta ) then
        return fail;
    fi;
    return eta;
end );

InstallMethod( DgNaturalTransformation, [ IsDgFunctorObject, IsDgFunctorObject, IsInt, IsList ],
  function ( F, G, n, parts )
    local eta;
    eta := DgNaturalTransformationOrFail( F, G, n, parts );
    if eta = fail then
        Error( "invalid components or failed graded naturality" );
    fi;
    return eta;
end );

InstallMethod( Differential, [ IsDgNaturalTransformation ], eta ->
    MorphismConstructor( Source( eta ), Pair( DegreeOfDgComplexMorphism( eta )+1,
        List( Morphisms( eta ), Differential ) ), Range( eta ) ) );

InstallMethod( IsClosedDgComplexMorphism, [ IsDgNaturalTransformation ],
    eta -> ForAll( Morphisms( eta ), IsClosedDgComplexMorphism ) );

InstallMethod( AsCapNaturalTransformation, [ IsDgNaturalTransformation ], function ( eta )
    local F, G, vertices, N;
    if not IsClosedDgComplexMorphismInDegreeZero( eta ) then
        Error( "expected a closed degree-zero transformation" );
    fi;
    F := ObjectDatum( Source( eta ) );
    G := ObjectDatum( Range( eta ) );
    vertices := SetOfObjects( SourceOfFunctor( F ) );
    N := NaturalTransformation( F, G );
    AddNaturalTransformationFunction( N, { U, X, V } -> eta[Position( vertices, X )] );
    return N;
end );

InstallMethod( BasisOfHomogeneousDgMorphisms, [ IsDgFunctorObject, IsDgFunctorObject, IsInt ],
    _dgcomplexes_HomogeneousBasis );

InstallMethod( \*, [ IsRat, IsDgNaturalTransformation ], { r, a } ->
    MorphismConstructor( Source( a ), Pair( DegreeOfDgComplexMorphism( a ),
        List( Morphisms( a ), f -> r * f ) ), Range( a ) ) );

InstallMethod( AdditiveInverse, [ IsDgNaturalTransformation ], a -> -1 * a );

InstallMethod( \+, [ IsDgNaturalTransformation, IsDgNaturalTransformation ],
  function ( a, b )
    if not IsIdenticalObj( CapCategory( a ), CapCategory( b ) ) or
        DegreeOfDgComplexMorphism( a ) <> DegreeOfDgComplexMorphism( b ) or
        Source( a ) <> Source( b ) or Range( a ) <> Range( b ) then
        Error( "expected parallel transformations of the same degree" );
    fi;
    return MorphismConstructor( Source( a ), Pair( DegreeOfDgComplexMorphism( a ),
        ListN( Morphisms( a ), Morphisms( b ), \+ ) ), Range( a ) );
end );

InstallMethod( \-, [ IsDgNaturalTransformation, IsDgNaturalTransformation ],
    { a, b } -> a + AdditiveInverse( b ) );
