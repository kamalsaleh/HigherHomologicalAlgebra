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

InstallMethod( DgPresentationPaths, [ IsGeneratedDgSubcategory ],
  function ( S )
    if not HasDgPresentationData( S ) then
        Error( "expected a DG category constructed from a presentation" );
    fi;
    return _dgcomplexes_FreePaths( [1..Length( SetOfObjects( S ) )], DgPresentationData( S )[1] );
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
            sign := sign * (-1)^E[a][3];
        else
            sign := sign * (-1)^( E[-a][3]+1 );
        fi;
    od;
    return terms;
end );

# Generate the two-sided ideal by r and Dr. No higher derivatives are
# needed because the free differential already squares to zero.
BindGlobal( "_dgcomplexes_PathRelations", function ( S, s, t )
    local E, paths, names, letter, rows, r, terms, derived, term, u, v, p, q, row;
    E := DgPresentationData( S )[1];
    paths := DgPresentationPaths( S );
    names := NamesOfDgGenerators( S );
    letter := name -> Position( names, name ) - Length( SetOfObjects( S ) );
    rows := [];
    for r in DgPresentationData( S )[2] do
        terms := List( Last( r ), z -> [ z[1], List( z[2], letter ) ] );
        if r[1] = "d" then
            Add( terms, [ -1, [ -letter( r[2] ) ] ] );
        fi;
        derived := Concatenation( List( terms, z ->
            List( _dgcomplexes_DeriveWord( E, z[2] ), d -> [ z[1]*d[1], d[2] ] ) ) );
        term := terms[1][2];
        u := E[AbsInt( term[1] )][1];
        v := E[AbsInt( Last( term ) )][2];
        for p in Filtered( paths, x -> x[1] = s and x[2] = u ) do
            for q in Filtered( paths, x -> x[1] = v and x[2] = t ) do
                for row in [ terms, derived ] do
                    if not IsEmpty( row ) then
                        Add( rows, List( row, z -> [ z[1], Concatenation( p[4], z[2], q[4] ) ] ) );
                    fi;
                od;
            od;
        od;
    od;
    return rows;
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
    evaluate := function ( word )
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
    end;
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

BindGlobal( "_dgcomplexes_RealizePaths", function ( names, arrows, relations, paths )
    local objects, T;
    objects := List( [1..Length( names )], function ( i )
        local degrees;
        degrees := List( Filtered( paths, p -> p[2] = i ), p -> p[3] );
        return [ names[i], [ Minimum( degrees ), Maximum( degrees ) ] ];
    end );
    T := DgCochainComplexCategoryFromGeneratorsAndRelations( objects,
        List( arrows, a -> [ a[1], a[2], a[3], fail ] ), relations );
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
    return _dgcomplexes_RealizePaths( names{[1..m]}, arrows, data[2], DgPresentationPaths( S ) );
end );

InstallMethod( FaithfulDgRealizationFromGeneratorsAndRelations, [ IsList, IsList, IsList ],
  function ( names, arrows, relations )
    local vertices, index, E;
    vertices := [1..Length( names )];
    index := function ( x )
        if IsString( x ) then
            return Position( names, x );
        fi;
        return x;
    end;
    if not ForAll( arrows, a -> Length( a ) = 3 and Length( a[2] ) = 2 and
        ForAll( a[2], x -> index( x ) in vertices ) and IsInt( a[3] ) ) then
        Error( "expected an arrow name, two endpoints and an integer degree" );
    fi;
    E := List( arrows, a -> [ index( a[2][1] ), index( a[2][2] ), a[3] ] );
    return _dgcomplexes_RealizePaths( names, arrows, relations, _dgcomplexes_FreePaths( vertices, E ) );
end );
