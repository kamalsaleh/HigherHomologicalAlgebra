# SPDX-License-Identifier: GPL-2.0-or-later

# A positive letter i denotes arrow i and -i denotes its formal differential.
# A path stores source, target, total degree and word, in that order.
BindGlobal( "_dgcomplexes_FreePaths", function ( vertices, E )
    local paths, i, p, j, a;
    paths := List( vertices, v -> [ v, v, 0, [] ] );
    i := 1;
    while i <= Length( paths ) do
        p := paths[i];
        i := i + 1;
        for j in [1..Length( E )] do
            a := E[j];
            if a[1] = p[2] then
                if Length( p[4] ) + 1 >= Length( vertices ) then
                    Error( "DG path comparison requires an acyclic quiver" );
                fi;
                Add( paths, [ p[1], a[2], p[3]+a[3], Concatenation( p[4], [ j ] ) ] );
                Add( paths, [ p[1], a[2], p[3]+a[3]+1, Concatenation( p[4], [ -j ] ) ] );
            fi;
        od;
    od;
    return paths;
end );

BindGlobal( "_dgcomplexes_LetterDegree", function ( E, i )
    if i < 0 then
        return E[-i][3]+1;
    fi;
    return E[i][3];
end );

BindGlobal( "_dgcomplexes_DeriveWord", function ( E, word )
    local terms, sign, i, a, w;
    terms := [];
    sign := 1;
    for i in [1..Length( word )] do
        a := word[i];
        if a > 0 then
            w := ShallowCopy( word );
            w[i] := -a;
            Add( terms, [ sign, w ] );
        fi;
        sign := sign * (-1)^_dgcomplexes_LetterDegree( E, a );
    od;
    return terms;
end );

# The differential ideal is generated, as an ordinary ideal, by r and Dr.
BindGlobal( "_dgcomplexes_IdealRows", function ( E, labels, relations )
    local letter, rows, r, terms, derived, signature;
    letter := function ( name )
        local i;
        i := Position( labels, name );
        if i = fail then
            Error( "unknown DG arrow ", name );
        fi;
        return i;
    end;
    signature := function ( z )
        local w;
        w := z[2];
        if not IsRat( z[1] ) or IsEmpty( w ) then
            Error( "expected a rational coefficient and a nonempty path" );
        fi;
        if not ForAll( [2..Length( w )], i -> E[AbsInt( w[i-1] )][2] = E[AbsInt( w[i] )][1] ) then
            Error( "noncomposable path in DG relation" );
        fi;
        return [ E[AbsInt( w[1] )][1], E[AbsInt( Last( w ) )][2],
            Sum( w, i -> _dgcomplexes_LetterDegree( E, i ) ) ];
    end;
    rows := [];
    for r in relations do
        terms := List( Last( r ), z -> [ z[1], List( z[2], letter ) ] );
        if r[1] = "d" then
            Add( terms, [ -1, [ -letter( r[2] ) ] ] );
        elif r[1] <> "zero" or IsEmpty( terms ) then
            Error( "expected a d or zero relation" );
        fi;
        if Length( Set( terms, signature ) ) <> 1 then
            Error( "expected parallel terms of equal degree" );
        fi;
        derived := Concatenation( List( terms, z ->
            List( _dgcomplexes_DeriveWord( E, z[2] ), d -> [ z[1]*d[1], d[2] ] ) ) );
        Add( rows, terms );
        if not IsEmpty( derived ) then
            Add( rows, derived );
        fi;
    od;
    return rows;
end );

# Remove sources before deciding whether to enumerate free paths.
BindGlobal( "_dgcomplexes_HasCycles", function ( vertices, E )
    local remaining;
    while not IsEmpty( vertices ) do
        remaining := Intersection( vertices, List( Filtered( E, a -> a[1] in vertices ), a -> a[2] ) );
        if Length( remaining ) = Length( vertices ) then
            return true;
        fi;
        vertices := remaining;
    od;
    return false;
end );

# In the doubled quiver the second half of the arrows represents Da.
# Normal paths and normal forms both use the same reduced Groebner basis.
BindGlobal( "_dgcomplexes_NormalPathsOrFail", function ( vertices, E, labels, relations )
    local m, indices, names, arrows, q, k, F, generators, polynomial, rows, Q, G,
          decode, paths, s, t, f, w, reduce;

    m := Length( E );
    indices := [1..2*m];
    names := List( vertices, i -> Concatenation( "v", String( i ) ) );
    arrows := List( indices, i -> Concatenation( "u", String( i ) ) );
    q := FinQuiver( [ "dg", [ Length( vertices ), names, names ],
        [ 2*m, List( Concatenation( E, E ), a -> a[1] ),
          List( Concatenation( E, E ), a -> a[2] ), arrows, arrows ] ] );
    k := _dgcomplexes_PresentationField;
    F := k[ PathCategory( q ) ];
    generators := List( arrows, name -> F.(name) );
    polynomial := function ( row )
        local term;
        term := function ( z )
            local path;
            path := List( z[2], function ( i )
                if i < 0 then
                    return generators[m-i];
                fi;
                return generators[i];
            end );
            return z[1] * Iterated( path, PreCompose );
        end;
        return Iterated( List( row, term ), \+ );
    end;
    rows := List( _dgcomplexes_IdealRows( E, labels, relations ), polynomial );
    Q := F / Filtered( rows, r -> not IsZeroForMorphisms( r ) );
    if not HasExternalHoms( Q ) then
        return fail;
    fi;
    G := GroebnerBasisOfDefiningRelations( Q );
    decode := p -> List( MorphismIndices( p ), function ( i )
        if i > m then
            return m-i;
        fi;
        return i;
    end );
    paths := [];
    for s in vertices do
        for t in vertices do
            for f in BasisOfExternalHom( SetOfObjects( Q )[s], SetOfObjects( Q )[t] ) do
                w := decode( SupportMorphisms( MorphismDatum( Q, f ) )[1] );
                Add( paths, [ s, t, Sum( w, i -> _dgcomplexes_LetterDegree( E, i ) ), w ] );
            od;
        od;
    od;
    reduce := function ( terms )
        local normal;
        if IsEmpty( terms ) then
            return [];
        fi;
        normal := ReductionOfMorphism( F, polynomial( terms ), G );
        return ListN( CoefficientsList( normal ), SupportMorphisms( normal ),
            { c, p } -> [ c, decode( p ) ] );
    end;
    return rec( paths := paths, reduce := reduce, quotient := Q );
end );

BindGlobal( "_dgcomplexes_PathModelOrFail", function ( vertices, E, labels, relations )
    if _dgcomplexes_HasCycles( vertices, E ) then
        return _dgcomplexes_NormalPathsOrFail( vertices, E, labels, relations );
    fi;
    return rec( paths := _dgcomplexes_FreePaths( vertices, E ) );
end );

InstallMethod( DgPathModel, [ IsGeneratedDgSubcategory ],
  function ( S )
    local data, n, labels, model;
    if not HasDgPresentationData( S ) then
        Error( "expected a DG category constructed from a presentation" );
    fi;
    data := DgPresentationData( S );
    n := Length( SetOfObjects( S ) );
    labels := NamesOfDgGenerators( S ){[n+1..n+Length( data[1] )]};
    model := _dgcomplexes_PathModelOrFail( [1..n], data[1], labels, data[2] );
    if model = fail then
        Error( "no finite normal path basis for this DG presentation" );
    fi;
    return model;
end );

InstallMethod( DgPresentationPaths, [ IsGeneratedDgSubcategory ], S -> DgPathModel( S ).paths );

BindGlobal( "_dgcomplexes_PathRelations", function ( S, s, t )
    local E, paths, n, labels, rows, terms, term, u, v, p, q;
    if IsBound( DgPathModel( S ).reduce ) then
        # Normal words are already a quotient basis.
        return [];
    fi;
    E := DgPresentationData( S )[1];
    paths := DgPresentationPaths( S );
    n := Length( SetOfObjects( S ) );
    labels := NamesOfDgGenerators( S ){[n+1..n+Length( E )]};
    rows := [];
    for terms in _dgcomplexes_IdealRows( E, labels, DgPresentationData( S )[2] ) do
        term := terms[1][2];
        u := E[AbsInt( term[1] )][1];
        v := E[AbsInt( Last( term ) )][2];
        for p in Filtered( paths, x -> x[1] = s and x[2] = u ) do
            for q in Filtered( paths, x -> x[1] = v and x[2] = t ) do
                Add( rows, List( terms, z -> [ z[1], Concatenation( p[4], z[2], q[4] ) ] ) );
            od;
        od;
    od;
    return rows;
end );

BindGlobal( "_dgcomplexes_EvaluateWord", function ( X, arrows, word )
    local f, i;
    f := IdentityMorphism( X );
    for i in word do
        if i > 0 then
            f := PreCompose( f, arrows[i] );
        else
            f := PreCompose( f, Differential( arrows[-i] ) );
        fi;
    od;
    return HomStructure( f )[0];
end );

InstallMethodWithCache( DgRealizationOnHom, [ IsGeneratedDgObject, IsGeneratedDgObject ],
  function ( X, Y )
    local S, objects, s, t, paths, E, rows, H, ch, V, unit, words, vector, quotient,
          matrix, differential, evaluate, comparison, C, bounds, arrows;

    S := CapCategory( X );
    if not IsIdenticalObj( S, CapCategory( Y ) ) then
        Error( "expected two objects of one presentation" );
    fi;
    objects := SetOfObjects( S );
    s := Position( objects, X );
    t := Position( objects, Y );
    paths := Filtered( DgPresentationPaths( S ), p -> p[1] = s and p[2] = t );
    E := DgPresentationData( S )[1];
    rows := _dgcomplexes_PathRelations( S, s, t );
    H := AsCochainComplex( HomStructure( X, Y ) );
    ch := CapCategory( H );
    V := UnderlyingCategory( ch );
    unit := DistinguishedObjectOfHomomorphismStructure( S )[0];
    words := AsZFunction( n -> List( Filtered( paths, p -> p[3] = n ), Last ) );
    vector := function ( n, terms )
        local copies;
        if IsBound( DgPathModel( S ).reduce ) then
            terms := DgPathModel( S ).reduce( terms );
        fi;
        copies := List( words[n], w -> unit );
        if IsEmpty( terms ) then
            if IsEmpty( copies ) then
                return UniversalMorphismIntoZeroObject( unit );
            fi;
            return ZeroMorphism( unit, DirectSum( copies ) );
        fi;
        return Iterated( List( terms, z -> z[1] * InjectionOfCofactorOfDirectSum(
            copies, Position( words[n], z[2] ) ) ), \+ );
    end;
    matrix := function ( columns, target )
        if IsEmpty( columns ) then
            return UniversalMorphismFromZeroObject( target );
        fi;
        return UniversalMorphismFromDirectSum( columns );
    end;
    quotient := AsZFunction( function ( n )
        local relations;
        if IsEmpty( words[n] ) then
            return IdentityMorphism( ZeroObject( V ) );
        fi;
        relations := Filtered( rows, r -> r[1][2] in words[n] );
        return CokernelProjection( matrix( List( relations, r -> vector( n, r ) ),
            DirectSum( List( words[n], w -> unit ) ) ) );
    end );
    differential := AsZFunction( n -> ColiftAlongEpimorphism( quotient[n],
        PreCompose( matrix( List( words[n], w -> vector( n+1, _dgcomplexes_DeriveWord( E, w ) ) ),
            Source( quotient[n+1] ) ), quotient[n+1] ) ) );
    bounds := Concatenation( [ 0 ], List( paths, p -> p[3] ) );
    C := CreateComplex( ch, ApplyMap( quotient, Range ), differential, Minimum( bounds ), Maximum( bounds ) );
    arrows := GeneratingDgMorphisms( S );
    evaluate := word -> _dgcomplexes_EvaluateWord( X, arrows, word );
    comparison := AsZFunction( n -> ColiftAlongEpimorphism( quotient[n],
        matrix( List( words[n], evaluate ), H[n] ) ) );
    return CreateComplexMorphism( ch, C, comparison, H );
end );

InstallMethod( IsFaithfulDgRealization, [ IsGeneratedDgSubcategory ],
  function ( S )
    local X, Y, f, lo, hi;
    for X in SetOfObjects( S ) do
        for Y in SetOfObjects( S ) do
            f := DgRealizationOnHom( X, Y );
            if not IsWellDefinedForMorphisms( f ) then
                Error( "evaluation does not commute with the Hom differentials" );
            fi;
            lo := Minimum( LowerBound( Source( f ) ), LowerBound( Range( f ) ) );
            hi := Maximum( UpperBound( Source( f ) ), UpperBound( Range( f ) ) );
            if not ForAll( [lo..hi], i -> IsIsomorphism( f[i] ) ) then
                return false;
            fi;
        od;
    od;
    return true;
end );

BindGlobal( "_dgcomplexes_RealizePaths", function ( names, arrows, relations, model )
    local objects, T;
    objects := List( [1..Length( names )], function ( i )
        local degrees;
        degrees := List( Filtered( model.paths, p -> p[2] = i ), p -> p[3] );
        return [ names[i], [ Minimum( degrees ), Maximum( degrees ) ] ];
    end );
    T := DgCochainComplexCategoryFromGeneratorsAndRelations( objects,
        List( arrows, a -> [ a[1], a[2], a[3], fail ] ), relations );
    SetDgPathModel( T, model );
    if not IsFaithfulDgRealization( T ) then
        Error( "path bounds failed the DG realization comparison" );
    fi;
    return T;
end );

InstallMethod( FaithfulDgRealization, [ IsGeneratedDgSubcategory ],
  function ( S )
    local names, m, data, arrows;
    if IsFaithfulDgRealization( S ) then
        return S;
    fi;
    names := NamesOfDgGenerators( S );
    m := Length( SetOfObjects( S ) );
    data := DgPresentationData( S );
    arrows := List( [1..Length( data[1] )], i ->
        [ names[m+i], data[1][i]{[1,2]}, data[1][i][3] ] );
    return _dgcomplexes_RealizePaths( names{[1..m]}, arrows, data[2], DgPathModel( S ) );
end );

BindGlobal( "_dgcomplexes_WithChosenPathModel", function ( names, arrows, relations, choose, realize )
    local vertices, index, E, model;
    vertices := [1..Length( names )];
    index := function ( x )
        if IsString( x ) then
            return Position( names, x );
        fi;
        return x;
    end;
    if IsEmpty( names ) or not ForAll( names, IsString ) or Length( Set( names ) ) <> Length( names ) then
        Error( "expected distinct vertex names" );
    fi;
    if not ForAll( arrows, a -> Length( a ) = 3 and IsString( a[1] ) and Length( a[2] ) = 2 and
        ForAll( a[2], x -> index( x ) in vertices ) and IsInt( a[3] ) ) then
        Error( "expected an arrow name, two endpoints and an integer degree" );
    fi;
    if Length( Union( names, List( arrows, a -> a[1] ) ) ) <> Length( names ) + Length( arrows ) then
        Error( "expected distinct generator names" );
    fi;
    E := List( arrows, a -> [ index( a[2][1] ), index( a[2][2] ), a[3] ] );
    model := choose( vertices, E, List( arrows, a -> a[1] ), relations );
    if model = fail then
        return fail;
    fi;
    arrows := List( arrows, a -> [ a[1], List( a[2], index ), a[3] ] );
    return realize( names, arrows, relations, model );
end );

BindGlobal( "_dgcomplexes_WithPathModelOrFail", { names, arrows, relations, realize } ->
    _dgcomplexes_WithChosenPathModel( names, arrows, relations, _dgcomplexes_PathModelOrFail, realize ) );

InstallMethod( FaithfulDgRealizationFromGeneratorsAndRelationsOrFail, [ IsList, IsList, IsList ],
    { names, arrows, relations } -> _dgcomplexes_WithPathModelOrFail( names, arrows, relations,
        _dgcomplexes_RealizePaths ) );

InstallMethod( FaithfulDgRealizationFromGeneratorsAndRelations, [ IsList, IsList, IsList ],
  function ( names, arrows, relations )
    local S;
    S := FaithfulDgRealizationFromGeneratorsAndRelationsOrFail( names, arrows, relations );
    if S = fail then
        Error( "no finite normal path basis for this DG presentation" );
    fi;
    return S;
end );
