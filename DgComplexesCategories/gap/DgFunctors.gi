# SPDX-License-Identifier: GPL-2.0-or-later

# Both evaluations have the same domain, indexed by free or normal words.
# A concrete source may kill additional linear combinations of those words.
BindGlobal( "_dgcomplexes_HomMapOrFail", function ( X, Y, U, V, paths, arrows )
    local generators, H, K, degrees, parts, n, words, p, q, f;

    generators := GeneratingDgMorphisms( CapCategory( X ) );
    H := AsCochainComplex( HomStructure( X, Y ) );
    K := AsCochainComplex( HomStructure( U, V ) );
    degrees := Set( paths, path -> path[3] );
    parts := [];
    for n in degrees do
        words := List( Filtered( paths, path -> path[3] = n ), Last );
        p := UniversalMorphismFromDirectSum( List( words,
            w -> _dgcomplexes_EvaluateWord( X, generators, w ) ) );
        q := UniversalMorphismFromDirectSum( List( words,
            w -> _dgcomplexes_EvaluateWord( U, arrows, w ) ) );
        if not IsZeroForMorphisms( PreCompose( KernelEmbedding( p ), q ) ) then
            return fail;
        fi;
        Add( parts, ColiftAlongEpimorphism( p, q ) );
    od;
    f := CreateComplexMorphism( CapCategory( H ), H, function ( i )
        local pos;
        pos := Position( degrees, i );
        if pos = fail then
            return ZeroMorphism( H[i], K[i] );
        fi;
        return parts[pos];
    end, K );
    if not IsWellDefinedForMorphisms( f ) then
        return fail;
    fi;
    return f;
end );

InstallMethod( DgFunctorByImagesOrFail,
  [ IsGeneratedDgSubcategory, IsGeneratedDgSubcategory, IsList, IsList ],
  function ( S, T, objects, arrows )
    local vertices, data, E, labels, indices, i, a, r, maps, paths, F, pos;

    if not HasDgPresentationData( S ) or not IsIdenticalObj(
        RangeCategoryOfHomomorphismStructure( S ), RangeCategoryOfHomomorphismStructure( T ) ) then
        return fail;
    fi;
    vertices := SetOfObjects( S );
    indices := [1..Length( vertices )];
    data := DgPresentationData( S );
    E := data[1];
    if not IsDenseList( objects ) or not IsDenseList( arrows ) or
        Length( objects ) <> Length( vertices ) or Length( arrows ) <> Length( E ) or
        not ForAll( objects, X -> IsGeneratedDgObject( X ) and IsIdenticalObj( CapCategory( X ), T )
            and IsWellDefinedForObjects( X ) ) then
        return fail;
    fi;
    for i in [1..Length( E )] do
        a := arrows[i];
        if not IsGeneratedDgMorphism( a ) or not IsIdenticalObj( CapCategory( a ), T ) or
            not IsWellDefinedForMorphisms( a ) or DegreeOfDgComplexMorphism( a ) <> E[i][3] or
            not IsEqualForObjects( Source( a ), objects[E[i][1]] ) or
            not IsEqualForObjects( Range( a ), objects[E[i][2]] ) then
            return fail;
        fi;
    od;
    labels := NamesOfDgGenerators( S ){[Length( vertices )+1..Length( vertices )+Length( E )]};
    for r in data[2] do
        if not IsZeroForMorphisms( HomStructure( _dgcomplexes_Relation( r, labels, arrows ) )[0] ) then
            return fail;
        fi;
    od;

    paths := DgPresentationPaths( S );
    maps := List( indices, i -> List( indices, j ->
        _dgcomplexes_HomMapOrFail( vertices[i], vertices[j], objects[i], objects[j],
            Filtered( paths, p -> p[1] = i and p[2] = j ), arrows ) ) );
    if ForAny( maps, row -> fail in row ) then
        return fail;
    fi;
    objects := ShallowCopy( objects );
    pos := X -> Position( vertices, X );
    F := CapFunctor( "DG functor by images", S, T );
    SetDgFunctorHomMaps( F, maps );
    AddObjectFunction( F, X -> objects[pos( X )] );
    AddMorphismFunction( F, function ( U, f, V )
        local n, alpha, v, eta;
        n := DegreeOfDgComplexMorphism( f );
        alpha := maps[pos( Source( f ) )][pos( Range( f ) )];
        v := PreCompose( HomStructure( f )[0], alpha[n] );
        eta := DgCochainComplexMorphism( DistinguishedObjectOfHomomorphismStructure( T ),
            HomStructure( U, V ), n, [ v ], 0 );
        return HomStructure( U, V, eta );
    end );
    return F;
end );

InstallMethod( DgFunctorByImages,
  [ IsGeneratedDgSubcategory, IsGeneratedDgSubcategory, IsList, IsList ],
  function ( S, T, objects, arrows )
    local F;
    F := DgFunctorByImagesOrFail( S, T, objects, arrows );
    if F = fail then
        Error( "the images do not define a DG functor between these categories" );
    fi;
    return F;
end );

InstallMethod( DgFunctorOnHom, [ IsCapFunctor, IsGeneratedDgObject, IsGeneratedDgObject ],
  function ( F, X, Y )
    local vertices;
    if not HasDgFunctorHomMaps( F ) or not IsIdenticalObj( CapCategory( X ), SourceOfFunctor( F ) ) or
        not IsIdenticalObj( CapCategory( Y ), SourceOfFunctor( F ) ) then
        Error( "expected a DG functor by images and two objects of its source" );
    fi;
    vertices := SetOfObjects( SourceOfFunctor( F ) );
    return DgFunctorHomMaps( F )[Position( vertices, X )][Position( vertices, Y )];
end );

InstallMethod( DgFunctorOnCohomology, [ IsCapFunctor, IsGeneratedDgObject, IsGeneratedDgObject, IsInt ],
    { F, X, Y, n } -> CohomologyFunctorialAt( DgFunctorOnHom( F, X, Y ), n ) );
