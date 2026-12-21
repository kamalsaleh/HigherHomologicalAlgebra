# SPDX-License-Identifier: GPL-2.0-or-later
# DgComplexesCategories: Category of graded (co)chain complexes of an additive category
#
# Implementations
#

# All presentations must share the same CAP category of rational rows.
BindGlobal( "_dgcomplexes_PresentationField", HomalgFieldOfRationals( ) );
BindGlobal( "_dgcomplexes_PresentationRows", CategoryOfRows( _dgcomplexes_PresentationField ) );

# _dgcomplexes_RandomDirectedCollectionDatum( objects_infos, nr_generating_morphisms )
#
# Randomly generates a directed collection datum suitable for
# DgCochainComplexCategoryFromGeneratorsAndRelations.
#
# Arguments:
#   objects_infos := [ nr_objects, bounds ]
#     - nr_objects: positive integer, the number of exceptional objects E_1 < ... < E_n
#     - bounds: [ lower, upper ], the cohomological support interval shared by all objects
#   nr_generating_morphisms: non-negative integer, the number of generating Hom-spaces to add
#     (each becomes a single degree-0 morphism E_i -> E_j with i < j, chosen randomly)
#
# Returns [ objects, morphisms, relations ] where each morphism f satisfies d(f) = 0.
BindGlobal( "_dgcomplexes_RandomDirectedCollectionDatum",
  
  function( objects_infos, nr_generating_morphisms )
    local nr_objects, bounds, objects, sources, ranges, generating_morphisms, morphisms, relations, name, latex, info, i;
    
    nr_objects := objects_infos[1];
    bounds := objects_infos[2];
    
    objects := List( [ 1 .. nr_objects ], i -> [ Concatenation( "E", String( i ) ), bounds, Concatenation( "E_{", String( i ), "}" ) ] );
    
    sources := List( [ 1 .. nr_generating_morphisms ], i -> Random( [ 1 .. nr_objects - 1 ] ) );
    ranges := List( [ 1 .. nr_generating_morphisms ], i -> Random( [ sources[i] + 1 .. nr_objects ] ) );
    
    generating_morphisms := Collected( ListN( sources, ranges, { s, r } -> [ s, r ] ) );
    
    morphisms := [];
    relations := [];
    
    for info in generating_morphisms do
      
      for i in [ 1 .. info[2] ] do
        
        name := Concatenation( "f", String( info[1][1] ), "_", String( info[1][2] ), "_", String( i ) );
        latex := Concatenation( "f_{", String( info[1][1] ), ",", String( info[1][2] ), ",", String( i ), "}" );
        
        Add( morphisms, [ name, [ objects[info[1][1]][1], objects[info[1][2]][1] ], 0, bounds, latex ] );
        Add( relations, [ "d", name, [ ] ] );
        
      od;
        
    od;
    
    return [ objects, morphisms, relations ];
    
end );

InstallMethod( DgGenerator, [ IsGeneratedDgSubcategory, IsString ],
  function ( S, name )
    local i;
    if not HasNamesOfDgGenerators( S ) then
        Error( "the generators have no assigned names" );
    fi;
    i := Position( NamesOfDgGenerators( S ), name );
    if i = fail then
        Error( "unknown DG generator ", name );
    fi;
    return Concatenation( SetOfObjects( S ), GeneratingDgMorphisms( S ) )[i];
end );

# Evaluate a homogeneous relation in the free component category.
BindGlobal( "_dgcomplexes_Relation", function ( rel, names, maps )
    local lookup, word, terms, f;
    lookup := function ( name )
        local i;
        i := Position( names, name );
        if i = fail then
            Error( "unknown arrow ", name );
        fi;
        return maps[i];
    end;
    word := function ( term )
        local path, f, g;
        if Length( term ) <> 2 or not IsRat( term[1] ) or IsEmpty( term[2] ) then
            Error( "expected a rational coefficient and a nonempty path" );
        fi;
        path := List( term[2], lookup );
        f := path[1];
        for g in path{[2..Length( path )]} do
            if not IsEqualForObjects( Range( f ), Source( g ) ) then
                Error( "noncomposable path" );
            fi;
            f := PreCompose( f, g );
        od;
        return term[1] * f;
    end;
    if Length( rel ) = 3 and rel[1] = "d" then
        terms := Concatenation( [ Differential( lookup( rel[2] ) ) ],
            List( rel[3], t -> AdditiveInverse( word( t ) ) ) );
    elif Length( rel ) = 2 and rel[1] = "zero" and not IsEmpty( rel[2] ) then
        terms := List( rel[2], word );
    else
        Error( "expected a structured d or zero relation" );
    fi;
    f := terms[1];
    if not ForAll( terms, g -> DegreeOfDgComplexMorphism( g ) = DegreeOfDgComplexMorphism( f )
        and IsEqualForObjects( Source( g ), Source( f ) ) and IsEqualForObjects( Range( g ), Range( f ) ) ) then
        Error( "expected parallel terms of the same degree" );
    fi;
    return Iterated( terms, \+ );
end );

InstallGlobalFunction( DgCochainComplexCategoryFromGeneratorsAndRelations, function ( arg... )
    local objects, arrows, relations, names, labels, bounds, index, vertices, edges, display, edgeLabels,
        vertex, edge, diffs, components, endpoints, i, j, a, s, t, n, lo, hi, q, k, F,
        realize, free, equations, X, f, data, S;

    if Length( arg ) = 1 then
        arg := arg[1];
    fi;
    if Length( arg ) <> 3 or IsEmpty( arg[1] ) then
        Error( "expected objects, arrows and relations" );
    fi;
    objects := arg[1];
    arrows := arg[2];
    relations := arg[3];
    names := List( objects, x -> x[1] );
    labels := List( arrows, x -> x[1] );
    if not ForAll( Concatenation( names, labels ), IsString ) or
        Length( Union( names, labels ) ) <> Length( names ) + Length( labels ) then
        Error( "expected distinct generator names" );
    fi;
    bounds := List( objects, x -> x[2] );
    if not ForAll( bounds, b -> Length( b ) = 2 and ForAll( b, IsInt ) and b[1] <= b[2] ) then
        Error( "invalid object bounds" );
    fi;
    index := function ( x )
        if IsString( x ) then
            return Position( names, x );
        fi;
        return x;
    end;

    # Internal names are independent of user names and of signed degrees.
    vertices := Concatenation( List( [1..Length( objects )], i ->
        List( [bounds[i][1]..bounds[i][2]], j -> [ i, j ] ) ) );
    vertex := { i, j } -> Position( vertices, [ i, j ] );
    display := function ( entry, pos )
        if IsBound( entry[pos] ) then
            return entry[pos];
        fi;
        return entry[1];
    end;
    edges := [ ];
    edgeLabels := [ ];
    edge := function ( u, v, label, degree )
        Add( edgeLabels, Concatenation( label, "^{", String( degree ), "}" ) );
        Add( edges, [ u, v ] );
        return Concatenation( "m", String( Length( edges ) ) );
    end;
    diffs := List( [1..Length( objects )], i -> List( [bounds[i][1]..bounds[i][2]-1],
        j -> edge( vertex( i, j ), vertex( i, j+1 ), Concatenation( "d_{", display( objects[i], 3 ), "}" ), j ) ) );
    components := [ ];
    endpoints := [ ];
    for a in arrows do
        if Length( a[2] ) <> 2 or not ForAll( a[2], x -> index( x ) in [1..Length( objects )] ) or not IsInt( a[3] ) then
            Error( "invalid endpoints or degree" );
        fi;
        s := index( a[2][1] );
        t := index( a[2][2] );
        n := a[3];
        lo := Maximum( bounds[s][1], bounds[t][1]-n );
        hi := Minimum( bounds[s][2], bounds[t][2]-n );
        if a[4] <> fail then
            if Length( a[4] ) <> 2 or not ForAll( a[4], IsInt ) or a[4][1] < lo or a[4][2] > hi then
                Error( "component bounds outside overlap" );
            fi;
            lo := a[4][1];
            hi := a[4][2];
        fi;
        if lo > hi and a[4] <> fail then
            Error( "empty component interval" );
        fi;
        Add( endpoints, [ s, t, n, lo ] );
        Add( components, List( [lo..hi], j -> edge( vertex( s, j ), vertex( t, j+n ), display( a, 5 ), j ) ) );
    od;
    q := FinQuiver( [ "q",
        [ Length( vertices ), List( [1..Length( vertices )], i -> Concatenation( "v", String( i ) ) ),
          List( vertices, v -> Concatenation( display( objects[v[1]], 3 ), "^{", String( v[2] ), "}" ) ) ],
        [ Length( edges ), List( edges, First ), List( edges, Last ),
          Concatenation( Concatenation( diffs, components ) ), edgeLabels ] ] );
    k := _dgcomplexes_PresentationField;
    F := k[ PathCategory( q ) ];
    realize := function ( A )
        local P, dg, complexes, maps, component;
        P := AdditiveClosure( A );
        dg := DgCochainComplexCategory( P );
        component := name -> A.(name) / P;
        complexes := List( [1..Length( objects )], function ( i )
            local l, v;
            l := bounds[i][1];
            if IsEmpty( diffs[i] ) then
                v := component( Concatenation( "v", String( vertex( i, l ) ) ) );
                return DgCochainComplex( dg, Differentials( DgCochainComplex( dg,
                    [ UniversalMorphismIntoZeroObject( v ) ], l ) ), l, l );
            fi;
            return DgCochainComplex( dg, List( diffs[i], component ), l );
        end );
        maps := List( [1..Length( arrows )], function ( i )
            local e;
            e := endpoints[i];
            if IsEmpty( components[i] ) then
                return DgCochainComplexMorphism( complexes[e[1]], complexes[e[2]], e[3],
                    AsZFunction( j -> ZeroMorphism( complexes[e[1]][j], complexes[e[2]][j+e[3]] ) ) );
            fi;
            return DgCochainComplexMorphism( complexes[e[1]], complexes[e[2]], e[3],
                List( components[i], component ), e[4] );
        end );
        return [ complexes, maps ];
    end;

    free := realize( F );
    equations := [ ];
    for X in free[1] do
        for i in [LowerBoundOfDgComplex( X )..UpperBoundOfDgComplex( X )-2] do
            Add( equations, MorphismMatrix( PreCompose( X^i, X^(i+1) ) )[1,1] );
        od;
    od;
    for a in relations do
        f := _dgcomplexes_Relation( a, labels, free[2] );
        n := DegreeOfDgComplexMorphism( f );
        lo := Maximum( LowerBoundOfDgComplex( Source( f ) ), LowerBoundOfDgComplex( Range( f ) )-n );
        hi := Minimum( UpperBoundOfDgComplex( Source( f ) ), UpperBoundOfDgComplex( Range( f ) )-n );
        for j in [lo..hi] do
            Add( equations, MorphismMatrix( f[j] )[1,1] );
        od;
    od;
    data := realize( AlgebroidFromDataTables( F / equations :
        keep_zero_generating_morphisms := true, range_of_HomStructure := _dgcomplexes_PresentationRows ) );
    S := GeneratedDgSubcategory( data[1], data[2] );
    SetNamesOfDgGenerators( S, Immutable( Concatenation( names, labels ) ) );
    SetDgPresentationData( S, Immutable( [ endpoints, relations ] ) );
    return S;
end );
