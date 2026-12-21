# SPDX-License-Identifier: GPL-2.0-or-later

# Columns are generalized elements of the ambient Hom term.
BindGlobal( "_dgcomplexes_SpanEmbedding", function ( basis, term )
    if IsEmpty( basis ) then
        return UniversalMorphismFromZeroObject( term );
    fi;
    return UniversalMorphismFromDirectSum( List( basis, f -> HomStructure( f )[0] ) );
end );

BindGlobal( "_dgcomplexes_SelectBlock", { basis, X, Y, n } ->
    Filtered( basis, f -> DegreeOfDgComplexMorphism( f ) = n and
        IsEqualForObjects( Source( f ), X ) and IsEqualForObjects( Range( f ), Y ) ) );

# The Leibniz rule reduces differential closure to adjoining the
# differentials of the generators. Only independent words need extending.
BindGlobal( "_dgcomplexes_GeneratedBasis", function ( objects, arrows )
    local letters, basis, pending, i, f, v, block;

    letters := Concatenation( arrows, List( arrows, Differential ) );
    basis := [ ];
    pending := List( objects, IdentityMorphism );
    i := 1;
    while i <= Length( pending ) do
        f := pending[i];
        i := i + 1;
        v := HomStructure( f )[0];
        block := _dgcomplexes_SelectBlock( basis, Source( f ), Range( f ), DegreeOfDgComplexMorphism( f ) );
        if not IsLiftable( v, _dgcomplexes_SpanEmbedding( block, Range( v ) ) ) then
            Add( basis, f );
            Append( pending, List( Filtered( letters, g -> IsEqualForObjects( Range( f ), Source( g ) ) ),
                g -> PreCompose( f, g ) ) );
        fi;
    od;
    return basis;
end );

InstallMethod( EmbeddingOfGeneratedDgHom, [ IsGeneratedDgObject, IsGeneratedDgObject ],
  function ( X, Y )
    local H, ch, inclusions, diffs, C;

    H := AsCochainComplex( HomStructure( UnderlyingCell( X ), UnderlyingCell( Y ) ) );
    ch := CapCategory( H );
    inclusions := AsZFunction( n -> _dgcomplexes_SpanEmbedding(
        List( BasisOfHomogeneousDgMorphisms( X, Y, n ), UnderlyingCell ), H[n] ) );
    diffs := AsZFunction( n -> LiftAlongMonomorphism( inclusions[n+1],
        PreCompose( inclusions[n], H^n ) ) );
    C := CreateComplex( ch, ApplyMap( inclusions, Source ), diffs, LowerBound( H ), UpperBound( H ) );
    return CreateComplexMorphism( ch, C, inclusions, H );
end );

InstallMethod( IsInGeneratedDgSubcategory, [ IsGeneratedDgSubcategory, IsDgCochainComplexMorphism ],
  function ( S, f )
    local X, Y, n;

    if not IsIdenticalObj( AmbientCategory( S ), CapCategory( f ) ) then
        return false;
    fi;
    X := AsSubcategoryCell( S, Source( f ) );
    Y := AsSubcategoryCell( S, Range( f ) );
    n := DegreeOfDgComplexMorphism( f );
    return IsWellDefinedForObjects( X ) and IsWellDefinedForObjects( Y ) and
        IsWellDefinedForMorphisms( f ) and IsLiftable( HomStructure( f )[0], EmbeddingOfGeneratedDgHom( X, Y )[n] );
end );

BindGlobal( "_dgcomplexes_InstallGeneratedHom", function ( S )
    SetRangeCategoryOfHomomorphismStructure( S, RangeCategoryOfHomomorphismStructure( AmbientCategory( S ) ) );
    SetIsEquippedWithHomomorphismStructure( S, true );
    AddDistinguishedObjectOfHomomorphismStructure( S,
        S -> DistinguishedObjectOfHomomorphismStructure( AmbientCategory( S ) ) );
    AddHomomorphismStructureOnObjects( S, { S, X, Y } ->
        AsDgCochainComplex( Source( EmbeddingOfGeneratedDgHom( X, Y ) ) ) );
    AddInterpretMorphismAsMorphismFromDistinguishedObjectToHomomorphismStructureWithGivenObjects( S,
      function ( S, unit, f, H )
        local n, inc;
        n := DegreeOfDgComplexMorphism( f );
        inc := EmbeddingOfGeneratedDgHom( Source( f ), Range( f ) );
        return DgCochainComplexMorphism( unit, H, n,
            [ LiftAlongMonomorphism( inc[n], HomStructure( UnderlyingCell( f ) )[0] ) ], 0 );
    end );
    AddInterpretMorphismFromDistinguishedObjectToHomomorphismStructureAsMorphism( S,
      function ( S, X, Y, eta )
        local n, inc, H, v;
        n := DegreeOfDgComplexMorphism( eta );
        inc := EmbeddingOfGeneratedDgHom( X, Y );
        H := HomStructure( UnderlyingCell( X ), UnderlyingCell( Y ) );
        v := DgCochainComplexMorphism( Source( eta ), H, n, [ PreCompose( eta[0], inc[n] ) ], 0 );
        return AsSubcategoryCell( X, HomStructure( UnderlyingCell( X ), UnderlyingCell( Y ), v ), Y );
    end );
    AddHomomorphismStructureOnMorphismsWithGivenObjects( S,
      function ( S, H, f, g, L )
        local alpha, inc, out, d;
        alpha := HomStructure( UnderlyingCell( f ), UnderlyingCell( g ) );
        inc := EmbeddingOfGeneratedDgHom( Range( f ), Source( g ) );
        out := EmbeddingOfGeneratedDgHom( Source( f ), Range( g ) );
        d := DegreeOfDgComplexMorphism( alpha );
        return DgCochainComplexMorphism( H, L, d, AsZFunction( n ->
            LiftAlongMonomorphism( out[n+d], PreCompose( inc[n], alpha[n] ) ) ) );
    end );
end );

InstallMethod( GeneratedDgSubcategory, [ IsDenseList, IsDenseList ],
  function ( objects, arrows )
    local dg, S, contains, basis;

    if IsEmpty( objects ) or not IsDgCochainComplex( objects[1] ) then
        Error( "expected a nonempty list of DG cochain complexes" );
    fi;
    dg := CapCategory( objects[1] );
    if not ForAll( objects, X -> IsDgCochainComplex( X ) and IsIdenticalObj( CapCategory( X ), dg )
        and HasLowerBoundOfDgComplex( X ) and HasUpperBoundOfDgComplex( X ) and IsWellDefinedForObjects( X ) ) then
        Error( "expected bounded complexes in one DG category" );
    fi;
    objects := Immutable( ShallowCopy( objects ) );
    contains := X -> ForAny( objects, Y -> IsEqualForObjects( X, Y ) );
    if not ForAll( arrows, f -> IsDgCochainComplexMorphism( f ) and IsIdenticalObj( CapCategory( f ), dg )
        and contains( Source( f ) ) and contains( Range( f ) ) and IsWellDefinedForMorphisms( f ) ) then
        Error( "expected homogeneous maps between the given complexes" );
    fi;

    basis := _dgcomplexes_GeneratedBasis( objects, arrows );
    S := Subcategory( dg, "Generated DG subcategory" : FinalizeCategory := false,
        category_filter := IsGeneratedDgSubcategory, category_object_filter := IsGeneratedDgObject,
        category_morphism_filter := IsGeneratedDgMorphism );
    SetUnderlyingCategory( S, UnderlyingCategory( dg ) );
    SetAmbientBasisOfGeneratedDgSubcategory( S, basis );
    AddSetOfObjectsOfCategory( S, S -> List( objects, X -> AsSubcategoryCell( S, X ) ) );
    SetGeneratingDgMorphisms( S, List( arrows, f -> AsSubcategoryCell( S, f ) ) );
    AddIsWellDefinedForObjects( S, { S, X } -> contains( UnderlyingCell( X ) ) );
    AddIsWellDefinedForMorphisms( S, { S, f } ->
        IsInGeneratedDgSubcategory( S, UnderlyingCell( f ) ) and
        IsEqualForObjects( UnderlyingCell( Source( f ) ), Source( UnderlyingCell( f ) ) ) and
        IsEqualForObjects( UnderlyingCell( Range( f ) ), Range( UnderlyingCell( f ) ) ) );
    _dgcomplexes_InstallGeneratedHom( S );
    Finalize( S );
    return S;
end );

InstallMethod( BasisOfHomogeneousDgMorphisms, [ IsGeneratedDgObject, IsGeneratedDgObject, IsInt ],
  function ( X, Y, n )
    if not IsIdenticalObj( CapCategory( X ), CapCategory( Y ) ) then
        Error( "expected objects of one generated DG subcategory" );
    fi;
    return List( _dgcomplexes_SelectBlock( AmbientBasisOfGeneratedDgSubcategory( CapCategory( X ) ), UnderlyingCell( X ), UnderlyingCell( Y ), n ),
        f -> AsSubcategoryCell( X, f, Y ) );
end );

InstallMethod( DegreeOfDgComplexMorphism, [ IsGeneratedDgMorphism ], f -> DegreeOfDgComplexMorphism( UnderlyingCell( f ) ) );
InstallMethod( Morphisms, [ IsGeneratedDgMorphism ], f -> Morphisms( UnderlyingCell( f ) ) );
InstallMethod( LowerBoundOfDgComplexMorphism, [ IsGeneratedDgMorphism ], f -> LowerBoundOfDgComplexMorphism( UnderlyingCell( f ) ) );
InstallMethod( UpperBoundOfDgComplexMorphism, [ IsGeneratedDgMorphism ], f -> UpperBoundOfDgComplexMorphism( UnderlyingCell( f ) ) );
InstallMethod( Differential, [ IsGeneratedDgMorphism ], f -> AsSubcategoryCell( Source( f ), Differential( UnderlyingCell( f ) ), Range( f ) ) );

InstallMethod( \*, [ IsRat, IsGeneratedDgMorphism ],
    { r, f } -> AsSubcategoryCell( Source( f ), r * UnderlyingCell( f ), Range( f ) ) );

InstallMethod( AdditiveInverse, [ IsGeneratedDgMorphism ],
    f -> AsSubcategoryCell( Source( f ), AdditiveInverse( UnderlyingCell( f ) ), Range( f ) ) );

InstallMethod( \+, [ IsGeneratedDgMorphism, IsGeneratedDgMorphism ],
  function ( f, g )
    if not IsIdenticalObj( CapCategory( f ), CapCategory( g ) ) or
        DegreeOfDgComplexMorphism( f ) <> DegreeOfDgComplexMorphism( g ) or
        not IsEqualForObjects( Source( f ), Source( g ) ) or not IsEqualForObjects( Range( f ), Range( g ) ) then
        Error( "expected parallel maps of equal degree" );
    fi;
    return AsSubcategoryCell( Source( f ), UnderlyingCell( f ) + UnderlyingCell( g ), Range( f ) );
end );

InstallMethod( \-, [ IsGeneratedDgMorphism, IsGeneratedDgMorphism ],
    { f, g } -> f + AdditiveInverse( g ) );
