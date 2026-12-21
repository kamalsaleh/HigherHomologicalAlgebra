# SPDX-License-Identifier: GPL-2.0-or-later

# Choose homogeneous bases of the good truncation. When every degree
# zero boundary vanishes, cycles alone already give a strict model.
BindGlobal( "_DG_TILTING_CYCLES", function ( X, Y, H )
    local U, Z;
    U := DistinguishedObjectOfHomomorphismStructure( CapCategory( X ) );
    Z := CocyclesEmbeddingAt( H, 0 );
    return List( BasisOfExternalHom( ObjectDatum( U )[0], Source( Z ) ), v ->
        HomStructure( X, Y, DgHomCoordinateMorphism( U, HomStructure( X, Y ), 0, PreCompose( v, Z ) ) ) );
end );

# Replace one pivot by the identity. Normalized bar coordinates require
# the identity itself, even for a decomposable stalk or a complex.
BindGlobal( "_DG_TILTING_UNITAL", function ( X, basis )
    local e, c, pivot;
    e := IdentityMorphism( X );
    c := SolutionMat( List( basis, CoefficientsOfMorphism ), CoefficientsOfMorphism( e ) );
    pivot := PositionProperty( c, r -> not IsZero( r ) );
    return Concatenation( [ e ], basis{Difference( [1..Length( basis )], [ pivot ] )} );
end );

# The same table of ambient bases serves the triangle and both diagonal
# blocks. Indices distinguish coincident complexes at different vertices.
BindGlobal( "_DG_COORDINATE_BLOCK", function ( name, objects, bases, project, quotient )
    local C, ambient, indices, block, coordinates, degrees, element, realize, encode, F;
    ambient := CapCategory( objects[1] );
    indices := [1..Length( objects )];
    C := CreateCapCategory( name, IsDgTiltingBlockCategory, IsDgTiltingVertex,
        IsDgTiltingMap, IsCapCategoryTwoCell );
    SetIsDgCategory( C, true );
    SetIsObjectFiniteCategory( C, true );
    SetCommutativeSemiringOfLinearCategory( C, _dgcomplexes_PresentationField );
    SetIsLinearCategoryOverCommutativeRingWithFinitelyGeneratedFreeExternalHoms( C, true );
    AddObjectConstructor( C, function ( C, i )
        if not i in indices then
            Error( "unknown tilting vertex" );
        fi;
        return CreateCapCategoryObjectWithAttributes( C, DgTiltingIndex, i );
    end );
    AddObjectDatum( C, { C, X } -> DgTiltingIndex( X ) );
    AddSetOfObjectsOfCategory( C, C -> List( indices, i -> ObjectConstructor( C, i ) ) );
    AddIsWellDefinedForObjects( C, { C, X } -> ObjectDatum( X ) in indices );
    AddIsEqualForObjects( C, { C, X, Y } -> ObjectDatum( X ) = ObjectDatum( Y ) );
    block := { X, Y } -> bases[ObjectDatum( X )][ObjectDatum( Y )];
    coordinates := List( bases, row -> List( row, B -> List( B, project ) ) );
    degrees := List( bases, row -> List( row, B -> List( B, DegreeOfHomogeneousMorphismOrFail ) ) );
    AddMorphismConstructor( C, function ( C, X, v, Y )
        if Length( v ) <> Length( block( X, Y ) ) or not ForAll( v, IsRat ) then
            Error( "expected one rational coefficient per basis map" );
        fi;
        return CreateCapCategoryMorphismWithAttributes( C, X, Y, DgTiltingCoordinates, Immutable( v ) );
    end );
    AddMorphismDatum( C, { C, f } -> DgTiltingCoordinates( f ) );
    AddIsWellDefinedForMorphisms( C, { C, f } ->
        Length( MorphismDatum( f ) ) = Length( block( Source( f ), Range( f ) ) ) );
    AddIsEqualForMorphisms( C, { C, f, g } -> MorphismDatum( f ) = MorphismDatum( g ) );
    AddIsCongruentForMorphisms( C, { C, f, g } -> MorphismDatum( f ) = MorphismDatum( g ) );
    AddBasisOfExternalHom( C, { C, X, Y } -> List( IdentityMat( Length( block( X, Y ) ) ),
        v -> MorphismConstructor( C, X, v, Y ) ) );
    AddCoefficientsOfMorphism( C, { C, f } -> MorphismDatum( f ) );
    AddZeroMorphism( C, { C, X, Y } -> MorphismConstructor( C, X, List( block( X, Y ), b -> 0 ), Y ) );
    AddIdentityMorphism( C, { C, X } -> BasisOfExternalHom( X, X )[1] );
    AddIsZeroForMorphisms( C, { C, f } -> ForAll( MorphismDatum( f ), IsZero ) );
    element := { f, v } -> MorphismConstructor( C, Source( f ), v, Range( f ) );
    AddAdditionForMorphisms( C, { C, f, g } -> element( f, MorphismDatum( f ) + MorphismDatum( g ) ) );
    AddAdditiveInverseForMorphisms( C, { C, f } -> element( f, -MorphismDatum( f ) ) );
    AddMultiplyWithElementOfCommutativeSemiringForMorphisms( C,
        { C, r, f } -> element( f, r * MorphismDatum( f ) ) );
    AddDegreeHullOfMorphism( C, { C, f } ->
        Set( degrees[ObjectDatum( Source( f ) )][ObjectDatum( Range( f ) )] ) );
    AddHomogeneousComponentOfMorphism( C, function ( C, f, n )
        local d;
        d := degrees[ObjectDatum( Source( f ) )][ObjectDatum( Range( f ) )];
        return element( f, ListN( MorphismDatum( f ), d, function ( c, i )
            if n = i then
                return c;
            fi;
            return 0;
        end ) );
    end );
    realize := f -> LinearCombinationOfMorphisms( ambient, objects[ObjectDatum( Source( f ) )],
        MorphismDatum( f ), block( Source( f ), Range( f ) ), objects[ObjectDatum( Range( f ) )] );
    encode := function ( X, f, Y )
        local matrix;
        matrix := coordinates[ObjectDatum( X )][ObjectDatum( Y )];
        if IsEmpty( matrix ) then
            if not ForAll( project( f ), IsZero ) then
                Error( "nonzero map in a missing triangular block" );
            fi;
            return ZeroMorphism( X, Y );
        fi;
        return MorphismConstructor( C, X, SolutionMat( matrix, project( f ) ), Y );
    end;
    AddPreCompose( C, { C, f, g } -> encode( Source( f ),
        PreCompose( realize( f ), realize( g ) ), Range( g ) ) );
    AddDifferentialOfMorphism( C, { C, f } -> encode( Source( f ),
        DifferentialOfMorphism( realize( f ) ), Range( f ) ) );
    Finalize( C );
    # For quotient coordinates the chosen linear section need not
    # preserve products. Only the projection is a DG functor.
    if quotient then
        F := CapFunctor( "Projection onto degree-zero cohomology", ambient, C );
        AddObjectFunction( F, X -> ObjectConstructor( C, Position( objects, X ) ) );
        AddMorphismFunction( F, encode );
        SetIsDgFunctor( F, true );
        return F;
    fi;
    F := CapFunctor( "Realization in total DG complexes", C, ambient );
    AddObjectFunction( F, X -> objects[ObjectDatum( X )] );
    AddMorphismFunction( F, { X, f, Y } -> realize( f ) );
    SetIsDgFunctor( F, true );
    SetDgTiltingRealization( C, F );
    return C;
end );

BindGlobal( "_DG_TILTING_BLOCK", { name, objects, bases } ->
    _DG_COORDINATE_BLOCK( name, objects, bases, CoefficientsOfMorphism, false ) );

BindGlobal( "_DG_TILTING_COMPLEX", function ( X )
    if IsCochainComplex( X ) then
        return AsDgCochainComplex( X );
    fi;
    return X;
end );

InstallMethod( DgTiltingCategoryOrFail, [ IsList, IsList ],
  function ( projectives, summands )
    local dg, V, A, k, stalks, objects, left, right, all, hom, cyclesOnly,
          basis, bases, C, embedding, mixed;
    summands := List( summands, _DG_TILTING_COMPLEX );
    if IsEmpty( projectives ) or IsEmpty( summands ) or not IsDgCochainComplex( summands[1] ) then
        return fail;
    fi;
    dg := CapCategory( summands[1] );
    A := UnderlyingCategory( dg );
    if not ForAll( projectives, X -> IsCapCategoryObject( X ) and IsIdenticalObj( CapCategory( X ), A ) )
       or not ForAll( summands, X -> IsDgCochainComplex( X ) and IsIdenticalObj( CapCategory( X ), dg )
          and HasLowerBoundOfDgComplex( X ) and HasUpperBoundOfDgComplex( X )
          and IsWellDefinedForObjects( X ) ) then
        return fail;
    fi;
    V := TotalDgCategory( dg );
    if not CanCompute( V, "BasisOfExternalHom" ) or not CanCompute( V, "CoefficientsOfMorphism" ) then
        return fail;
    fi;
    k := CommutativeSemiringOfLinearCategory( V );
    if not ( IsRationals( k ) or ( HasIsRationalsForHomalg( k ) and IsRationalsForHomalg( k ) ) ) then
        return fail;
    fi;
    stalks := List( projectives, X -> DgCochainComplex( dg, [ UniversalMorphismIntoZeroObject( X ) ], 0 ) );
    objects := List( Concatenation( stalks, summands ), X -> ObjectConstructor( V, X ) );
    if ForAny( objects, X -> IsZeroForMorphisms( IdentityMorphism( X ) ) ) then
        return fail;
    fi;
    left := [1..Length( stalks )];
    all := [1..Length( objects )];
    right := Difference( all, left );
    hom := List( summands, X -> List( summands, Y -> AsCochainComplex( HomStructure( X, Y ) ) ) );
    if ForAny( Concatenation( hom ), H -> ForAny( CohomologySupport( H ), n -> n <> 0 ) ) then
        return fail;
    fi;
    cyclesOnly := ForAll( Concatenation( hom ), H -> IsZeroForObjects( CoboundariesAt( H, 0 ) ) );
    basis := function ( i, j )
        local X, Y, B, H;
        X := objects[i];
        Y := objects[j];
        if i in left then
            B := BasisOfExternalHom( X, Y );
        elif j in left then
            return [];
        else
            H := hom[i-Length( left )][j-Length( left )];
            B := _DG_TILTING_CYCLES( X, Y, H );
            if not cyclesOnly then
                B := Concatenation( B, Filtered( BasisOfExternalHom( X, Y ),
                    f -> DegreeOfHomogeneousMorphismOrFail( f ) < 0 ) );
            fi;
        fi;
        if i = j then
            return _DG_TILTING_UNITAL( X, B );
        fi;
        return B;
    end;
    bases := List( all, i -> List( all, j -> basis( i, j ) ) );
    C := _DG_TILTING_BLOCK( "Triangular DG category of complexes", objects, bases );
    # One common shift on the right block leaves all its degrees
    # unchanged. A composable string crosses the mixed block at most once.
    mixed := Concatenation( List( Cartesian( left, right ), t -> bases[t[1]][t[2]] ) );
    if not IsEmpty( mixed ) then
        SetDgBarVertexWeights( C, Concatenation( List( left, i -> 0 ),
            ListWithIdenticalEntries( Length( right ), Maximum( List( mixed, DegreeOfHomogeneousMorphismOrFail ) ) ) ) );
    fi;
    embedding := function ( indices, name )
        local D, F;
        D := _DG_TILTING_BLOCK( name, objects{indices}, List( bases{indices}, row -> row{indices} ) );
        F := CapFunctor( name, D, C );
        AddObjectFunction( F, X -> ObjectConstructor( C, indices[ObjectDatum( X )] ) );
        AddMorphismFunction( F, { X, f, Y } -> MorphismConstructor( C, X, MorphismDatum( f ), Y ) );
        SetIsDgFunctor( F, true );
        return F;
    end;
    SetDgTiltingEmbeddings( C, Pair( embedding( left, "Projective block" ), embedding( right, "Tilted block" ) ) );
    return C;
end );

InstallMethod( DgTiltingCategoryOrFail, [ IsList ],
  function ( summands )
    local A;
    summands := List( summands, _DG_TILTING_COMPLEX );
    if IsEmpty( summands ) or not IsDgCochainComplex( summands[1] ) then
        return fail;
    fi;
    A := UnderlyingCategory( CapCategory( summands[1] ) );
    if not CanCompute( A, "AdditiveGenerators" ) then
        return fail;
    fi;
    return DgTiltingCategoryOrFail( AdditiveGenerators( A ), summands );
end );

InstallMethod( DgTiltingCategoryOrFail, [ IsCochainComplex ], T -> DgTiltingCategoryOrFail( [ T ] ) );
InstallMethod( DgTiltingCategoryOrFail, [ IsDgCochainComplex ], T -> DgTiltingCategoryOrFail( [ T ] ) );

InstallMethod( DgTiltingComparisonAtOrFail, [ IsDgTiltingBlockCategory, IsInt, IsInt ],
  function ( C, p, n )
    local pair;
    if not HasDgTiltingEmbeddings( C ) then
        return fail;
    fi;
    pair := DgTiltingEmbeddings( C );
    return DgMoritaComparisonAtOrFail( pair[1], pair[2], p, n );
end );

InstallMethod( DgTriangularSquareEmbeddingsOrFail,
    [ IsList, IsList, IsPresentedDgCategory, IsPresentedDgCategory, IsList, IsList ],
  function ( left, right, P, Q, arrowsP, arrowsQ )
    local square, L, R, objects, diagonal, A, B, bases, C, vertices, F, G, i, j, block;
    if IsEmpty( left ) or IsEmpty( right ) or not IsDuplicateFreeList( Concatenation( left, right ) )
        or not ForAll( Concatenation( left, right ), X -> IsIdenticalObj( CapCategory( X ), CapCategory( left[1] ) ) )
        or ForAny( Cartesian( right, left ), t -> not IsEmpty( BasisOfExternalHom( t[1], t[2] ) ) ) then
        return fail;
    fi;
    square := V -> List( Cartesian( V, V ), t -> DgTensorProduct( t[1], t[2] ) );
    L := square( left );
    R := square( right );
    objects := Concatenation( L, R );
    # Choose the normal path coordinates on each diagonal. This absorbs
    # permutations and signs before computing any Hochschild restriction.
    diagonal := function ( D, V, arrows )
        local data, vertices, derivatives, basis, i, a;
        data := DgPresentationData( D )[2];
        vertices := SetOfObjects( D );
        if Length( V ) <> Length( vertices ) or Length( data ) <> Length( arrows ) then
            return fail;
        fi;
        for i in [1..Length( data )] do
            a := arrows[i];
            if not IsIdenticalObj( CapCategory( a ), CapCategory( V[1] ) ) or
                [ Source( a ), Range( a ) ] <> V{data[i][2]} then
                return fail;
            fi;
        od;
        derivatives := List( arrows, DifferentialOfMorphism );
        basis := { i, j } -> List( _DG_PATH_BLOCK( D, vertices[i], vertices[j] ),
            p -> _DG_EVALUATE_PATH( V[i], arrows, derivatives, p[4] ) );
        return List( [1..Length( V )], i -> List( [1..Length( V )], j -> basis( i, j ) ) );
    end;
    A := diagonal( P, L, arrowsP );
    B := diagonal( Q, R, arrowsQ );
    if A = fail or B = fail then
        return fail;
    fi;
    bases := Concatenation(
        List( [1..Length( L )], i -> Concatenation( A[i], List( R, Y -> BasisOfExternalHom( L[i], Y ) ) ) ),
        List( [1..Length( R )], i -> Concatenation( List( L, X -> [] ), B[i] ) ) );
    for i in [1..Length( objects )] do
        if IsEmpty( bases[i][i] ) or bases[i][i][1] <> IdentityMorphism( objects[i] ) then
            return fail;
        fi;
        for j in [1..Length( objects )] do
            block := bases[i][j];
            if Length( block ) <> Length( BasisOfExternalHom( objects[i], objects[j] ) ) or
               ( not IsEmpty( block ) and ( RankMat( List( block, CoefficientsOfMorphism ) ) <> Length( block )
                 or ForAny( block, a -> DegreeOfHomogeneousMorphismOrFail( a ) = fail ) ) ) then
                return fail;
            fi;
        od;
    od;
    C := _DG_TILTING_BLOCK( "Triangular DG tensor square", objects, bases );
    vertices := SetOfObjectsOfCategory( C );
    F := DgFullEmbeddingByBasisOrFail( P, C, vertices{[1..Length( L )]} );
    G := DgFullEmbeddingByBasisOrFail( Q, C, vertices{[Length( L )+1..Length( objects )]} );
    if F = fail or G = fail then
        return fail;
    fi;
    return [ F, G ];
end );
