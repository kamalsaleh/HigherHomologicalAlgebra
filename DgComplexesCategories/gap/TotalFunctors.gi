# SPDX-License-Identifier: GPL-2.0-or-later

InstallMethod( IdentityFunctor, [ IsGeneratedDgSubcategory ],
  function ( S )
    local F, vertices;
    F := IdentityMorphism( AsCatObject( S ) );
    vertices := SetOfObjectsOfCategory( S );
    SetDgFunctorHomMaps( F, List( vertices, X -> List( vertices,
        Y -> IdentityMorphism( AsCochainComplex( HomStructure( X, Y ) ) ) ) ) );
    return F;
end );

InstallMethod( PreCompose, [ IsCapFunctor and HasDgFunctorHomMaps, IsCapFunctor and HasDgFunctorHomMaps ],
  function ( F, G )
    local FG, vertices;
    FG := PreCompose( CapCategory( F ), F, G );
    vertices := SetOfObjects( SourceOfFunctor( F ) );
    SetDgFunctorHomMaps( FG, List( vertices, X -> List( vertices, Y ->
        PreCompose( DgFunctorOnHom( F, X, Y ),
            DgFunctorOnHom( G, ApplyFunctor( F, X ), ApplyFunctor( F, Y ) ) ) ) ) );
    return FG;
end );

InstallMethod( TotalDgFunctor, [ IsCapFunctor and HasDgFunctorHomMaps ],
  function ( F )
    local S, T, G;
    S := TotalDgCategory( SourceOfFunctor( F ) );
    T := TotalDgCategory( RangeOfFunctor( F ) );
    if HasIdentityFunctor( SourceOfFunctor( F ) ) and IsIdenticalObj( F, IdentityFunctor( SourceOfFunctor( F ) ) ) then
        return IdentityFunctor( S );
    fi;
    G := CapFunctor( Concatenation( "Total of ", Name( F ) ), S, T );
    AddObjectFunction( G, X -> ObjectConstructor( T, ApplyFunctor( F, ObjectDatum( X ) ) ) );
    AddMorphismFunction( G, { U, f, V } -> TotalDgMorphism( U, List( NonZeroDegreesOfMorphism( f ),
        n -> ApplyFunctor( F, HomogeneousComponentsOfMorphism( f )[n] ) ), V ) );
    SetUnderlyingHomogeneousDgFunctor( G, F );
    SetIsDgFunctor( G, true );
    return G;
end );

InstallMethod( IdentityFunctor, [ IsTotalDgCategory and IsDgCategory ],
  function ( T )
    local F;
    F := IdentityMorphism( AsCatObject( T ) );
    SetIsDgFunctor( F, true );
    if IsGeneratedDgSubcategory( UnderlyingCategory( T ) ) then
        SetUnderlyingHomogeneousDgFunctor( F, IdentityFunctor( UnderlyingCategory( T ) ) );
    fi;
    return F;
end );

InstallMethod( PreCompose,
    [ IsCapFunctor and IsDgFunctor and HasUnderlyingHomogeneousDgFunctor,
      IsCapFunctor and IsDgFunctor and HasUnderlyingHomogeneousDgFunctor ],
  function ( F, G )
    local FG;
    FG := PreCompose( CapCategory( F ), F, G );
    SetIsDgFunctor( FG, true );
    SetUnderlyingHomogeneousDgFunctor( FG,
        PreCompose( UnderlyingHomogeneousDgFunctor( F ), UnderlyingHomogeneousDgFunctor( G ) ) );
    if not HasTotalDgFunctor( UnderlyingHomogeneousDgFunctor( FG ) ) then
        SetTotalDgFunctor( UnderlyingHomogeneousDgFunctor( FG ), FG );
    fi;
    return FG;
end );

InstallMethod( DgFunctorOnHom, [ IsCapFunctor and HasUnderlyingHomogeneousDgFunctor, IsTotalDgObject, IsTotalDgObject ],
  function ( F, X, Y )
    if not IsIdenticalObj( SourceOfFunctor( F ), CapCategory( X ) ) or
       not IsIdenticalObj( SourceOfFunctor( F ), CapCategory( Y ) ) then
        Error( "expected two objects of the source of the functor" );
    fi;
    return DgFunctorOnHom( UnderlyingHomogeneousDgFunctor( F ), ObjectDatum( X ), ObjectDatum( Y ) );
end );

InstallMethod( DgFunctorOnCohomology, [ IsCapFunctor and HasUnderlyingHomogeneousDgFunctor, IsTotalDgObject, IsTotalDgObject, IsInt ],
    { F, X, Y, n } -> CohomologyFunctorialAt( DgFunctorOnHom( F, X, Y ), n ) );

InstallMethod( DgFunctorObject, [ IsCapFunctor and HasUnderlyingHomogeneousDgFunctor ],
  function ( F )
    local A;
    A := DgFunctorObject( UnderlyingHomogeneousDgFunctor( F ) );
    return ObjectConstructor( TotalDgCategory( CapCategory( A ) ), A );
end );

InstallMethod( TotalDgNaturalTransformationOrFail, [ IsCapFunctor, IsCapFunctor, IsList ],
  function ( F, G, parts )
    local S, T, vertices, A, B, degrees, terms;
    S := SourceOfFunctor( F );
    T := RangeOfFunctor( F );
    if not HasUnderlyingHomogeneousDgFunctor( F ) or not HasUnderlyingHomogeneousDgFunctor( G )
       or not IsIdenticalObj( S, SourceOfFunctor( G ) ) or not IsIdenticalObj( T, RangeOfFunctor( G ) )
       or not HasDgPresentationData( UnderlyingCategory( S ) ) then
        return fail;
    fi;
    vertices := SetOfObjectsOfCategory( S );
    if not IsDenseList( parts ) or Length( parts ) <> Length( vertices ) or
       not ForAll( [ 1 .. Length( vertices ) ], i -> IsTotalDgMorphism( parts[i] ) and
           IsIdenticalObj( CapCategory( parts[i] ), T ) and
           Source( parts[i] ) = ApplyFunctor( F, vertices[i] ) and
           Range( parts[i] ) = ApplyFunctor( G, vertices[i] ) and IsWellDefinedForMorphisms( parts[i] ) ) then
        return fail;
    fi;
    A := DgFunctorObject( F );
    B := DgFunctorObject( G );
    degrees := Union( List( parts, NonZeroDegreesOfMorphism ) );
    terms := List( degrees, n -> DgNaturalTransformationOrFail( ObjectDatum( A ), ObjectDatum( B ), n,
        List( parts, a -> HomogeneousComponentsOfMorphism( a )[n] ) ) );
    if fail in terms then
        return fail;
    fi;
    return TotalDgMorphism( A, terms, B );
end );

BindGlobal( "_DG_TOTAL_FUNCTOR_OF_OBJECT", A -> TotalDgFunctor( ObjectDatum( ObjectDatum( A ) ) ) );

InstallMethod( DgComponentAt, [ IsTotalDgNaturalTransformation, IsTotalDgObject ],
  function ( eta, X )
    local F, G, i;
    F := _DG_TOTAL_FUNCTOR_OF_OBJECT( Source( eta ) );
    G := _DG_TOTAL_FUNCTOR_OF_OBJECT( Range( eta ) );
    if not IsIdenticalObj( SourceOfFunctor( F ), CapCategory( X ) ) then
        Error( "expected an object of the source category" );
    fi;
    i := Position( SetOfObjectsOfCategory( CapCategory( X ) ), X );
    return TotalDgMorphism( ApplyFunctor( F, X ), List( NonZeroDegreesOfMorphism( eta ),
        n -> HomogeneousComponentsOfMorphism( eta )[n][i] ), ApplyFunctor( G, X ) );
end );

InstallMethod( AsCapNaturalTransformation, [ IsTotalDgNaturalTransformation ],
  function ( eta )
    local F, G, N;
    if not IsClosedDgMorphism( eta ) or not IsSubset( [ 0 ], NonZeroDegreesOfMorphism( eta ) ) then
        Error( "expected a closed degree-zero transformation" );
    fi;
    F := _DG_TOTAL_FUNCTOR_OF_OBJECT( Source( eta ) );
    G := _DG_TOTAL_FUNCTOR_OF_OBJECT( Range( eta ) );
    N := NaturalTransformation( F, G );
    AddNaturalTransformationFunction( N, { U, X, V } -> DgComponentAt( eta, X ) );
    return N;
end );

InstallMethod( DgFunctorCategory, [ IsTotalDgCategory, IsTotalDgCategory ],
    { S, T } -> TotalDgCategory( DgFunctorCategory( UnderlyingCategory( S ), UnderlyingCategory( T ) ) ) );

InstallMethod( VerticalPreCompose, [ IsTotalDgNaturalTransformation, IsTotalDgNaturalTransformation ],
    { eta, theta } -> PreCompose( eta, theta ) );

InstallMethod( HorizontalPreCompose, [ IsTotalDgNaturalTransformation, IsTotalDgNaturalTransformation ],
  function ( eta, theta )
    local F, G, H, K, S, vertices, components, result;
    F := _DG_TOTAL_FUNCTOR_OF_OBJECT( Source( eta ) );
    G := _DG_TOTAL_FUNCTOR_OF_OBJECT( Range( eta ) );
    H := _DG_TOTAL_FUNCTOR_OF_OBJECT( Source( theta ) );
    K := _DG_TOTAL_FUNCTOR_OF_OBJECT( Range( theta ) );
    if not IsIdenticalObj( RangeOfFunctor( F ), SourceOfFunctor( H ) ) then
        Error( "the transformation categories are not horizontally composable" );
    fi;
    S := SourceOfFunctor( F );
    vertices := SetOfObjectsOfCategory( S );
    components := List( vertices, X -> PreCompose( ApplyFunctor( H, DgComponentAt( eta, X ) ),
        DgComponentAt( theta, ApplyFunctor( G, X ) ) ) );
    result := TotalDgNaturalTransformationOrFail( PreCompose( F, H ), PreCompose( G, K ), components );
    if result = fail then
        Error( "horizontal composite failed graded naturality" );
    fi;
    return result;
end );

InstallMethod( DgGenerator, [ IsTotalDgCategory, IsString ],
  function ( T, name )
    local cell;
    cell := DgGenerator( UnderlyingCategory( T ), name );
    if IsCapCategoryObject( cell ) then
        return ObjectConstructor( T, cell );
    fi;
    return TotalDgMorphism( ObjectConstructor( T, Source( cell ) ), [ cell ], ObjectConstructor( T, Range( cell ) ) );
end );

InstallMethod( DgFunctorByImagesOrFail, [ IsTotalDgCategory, IsTotalDgCategory, IsList, IsList ],
  function ( S, T, objects, arrows )
    local D, E, degrees, parts, F;
    D := UnderlyingCategory( S );
    E := UnderlyingCategory( T );
    if not IsGeneratedDgSubcategory( D ) or not HasDgPresentationData( D ) or
       not IsGeneratedDgSubcategory( E ) or not IsDenseList( objects ) or not IsDenseList( arrows ) or
       not ForAll( objects, X -> IsTotalDgObject( X ) and IsIdenticalObj( CapCategory( X ), T ) ) or
       not ForAll( arrows, f -> IsTotalDgMorphism( f ) and IsIdenticalObj( CapCategory( f ), T )
           and IsWellDefinedForMorphisms( f ) ) then
        return fail;
    fi;
    degrees := List( GeneratingDgMorphisms( D ), DegreeOfDgComplexMorphism );
    if Length( arrows ) <> Length( degrees ) or not ForAll( [ 1 .. Length( arrows ) ],
        i -> IsSubset( [ degrees[i] ], NonZeroDegreesOfMorphism( arrows[i] ) ) ) then
        return fail;
    fi;
    parts := ListN( arrows, degrees, { f, n } -> HomogeneousComponentsOfMorphism( f )[n] );
    F := DgFunctorByImagesOrFail( D, E, List( objects, ObjectDatum ), parts );
    if F = fail then
        return fail;
    fi;
    return TotalDgFunctor( F );
end );

InstallMethod( DgFunctorByImages, [ IsTotalDgCategory, IsTotalDgCategory, IsList, IsList ],
  function ( S, T, objects, arrows )
    local F;
    F := DgFunctorByImagesOrFail( S, T, objects, arrows );
    if F = fail then
        Error( "the images do not define a strict DG functor" );
    fi;
    return F;
end );
