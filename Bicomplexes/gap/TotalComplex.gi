# SPDX-License-Identifier: GPL-2.0-or-later
# Bicomplexes: Bicomplexes for Abelian categories
#
# Implementations
#



BindGlobal( "TOTAL_COMPLEX_OF_BICOMPLEX",
  
  function( obj, sign )
    local bicomplexes_cat, complexes_cat, cat, l, b, r, a, indices, direct_summands, objs, diffs;
    
    bicomplexes_cat := CapCategory( obj );
    complexes_cat := UnderlyingCategory( ModelingCategory( bicomplexes_cat ) );
    cat := UnderlyingCategory( complexes_cat );
    
    l := LeftBound( obj );
    b := BelowBound( obj );
    r := RightBound( obj );
    a := AboveBound( obj );
    
    if IsInt( l ) and IsInt( b ) then
        indices := AsZFunction( index -> List( [ 0 .. index - l - b ], i -> [ l + i, index - l - i ] ) );
    elif IsInt( r ) and IsInt( a ) then
        indices := AsZFunction( index -> List( [ 0 .. r + a - index ], i -> [ r - i, index - r + i ] ) );
    elif IsInt( l ) and IsInt( r ) then
        indices := AsZFunction( index -> List( [ l .. r ], i -> [ i, index - i ] ) );
    elif IsInt( b ) and IsInt( a ) then
        indices := AsZFunction( index -> List( [ b .. a ], j -> [ index - j, j ] ) );
    else
        Error( "the total complex can not be computed!" );
    fi;
    
    direct_summands := ApplyMap( indices, list_of_pairs -> List( list_of_pairs, p -> ObjectAt( obj, p[1], p[2] ) ) );
    
    objs := ApplyMap( direct_summands, list_of_objects -> DirectSum( cat, list_of_objects ) );
    
    diffs := AsZFunction(
                index -> MorphismBetweenDirectSumsWithGivenDirectSums( cat,
                              objs[ index ],
                              direct_summands[index],
                              List( indices[index],
                                s -> List( indices[index+sign],
                                  function (r)
                                    if s[1] = r[1] then
                                      return VerticalDifferentialAt( obj, s[1], s[2] );
                                    elif s[2] = r[2] then
                                      return HorizontalDifferentialAt( obj, s[1], s[2] );
                                    else
                                      return ZeroMorphism( cat, ObjectAt( obj, s[1], s[2] ), ObjectAt( obj, r[1], r[2] ) );
                                    fi;
                              end ) ),
                              direct_summands[index+sign],
                              objs[index+sign]
                            ) );
    
    return CreateComplex( complexes_cat, objs, diffs, l+b, r+a );
    
end );

##
InstallMethod( TotalComplex,
          [ IsCochainBicomplex ],
  
  obj -> TOTAL_COMPLEX_OF_BICOMPLEX( obj, 1 )
);

##
InstallMethod( TotalComplex,
          [ IsChainBicomplex ],
  
  obj -> TOTAL_COMPLEX_OF_BICOMPLEX( obj, -1 )
);

##
# Recover the two layers of ApplyMap used by TOTAL_COMPLEX_OF_BICOMPLEX.
BindGlobal( "BICOMPLEXES_TOTAL_DIAGONALS", function( C )
    local summands;
    summands := BaseZFunctions( Objects( C ) )[1];
    return [ BaseZFunctions( summands )[1], summands ];
end );

InstallMethod( TotalComplexDiagonal, [ IsChainOrCochainComplex, IsInt ],
    { C, n } -> List( BICOMPLEXES_TOTAL_DIAGONALS( C ), f -> f[n] ) );

InstallMethod( TotalComplexFunctorial,
          [ IsChainOrCochainComplex, IsChainOrCochainBicomplexMorphism, IsChainOrCochainComplex ],
  
  function( source, mor, range )
    local bicomplexes_cat, complexes_cat, cat, s_objs, s_diagonals, r_objs, r_diagonals, mors;
    
    bicomplexes_cat := CapCategory( mor );
    complexes_cat := UnderlyingCategory( ModelingCategory( bicomplexes_cat ) );
    cat := UnderlyingCategory( complexes_cat );
    
    s_objs := Objects( source );
    s_diagonals := BICOMPLEXES_TOTAL_DIAGONALS( source );
    
    r_objs := Objects( range );
    r_diagonals := BICOMPLEXES_TOTAL_DIAGONALS( range );
    
    mors := AsZFunction(
              index -> MorphismBetweenDirectSumsWithGivenDirectSums( cat,
                              s_objs[ index ],
                              s_diagonals[2][index],
                              ListN( s_diagonals[2][index], s_diagonals[1][index],
                                {direct_summand_s, s} -> ListN( r_diagonals[2][index], r_diagonals[1][index],
                                  function (direct_summand_r, r)
                                    if s = r then
                                      return MorphismAt( mor, s[1], s[2] );
                                    else
                                      return ZeroMorphism( cat, direct_summand_s, direct_summand_r );
                                    fi;
                              end ) ),
                              r_diagonals[2][index],
                              r_objs[index]
                            ) );
    
    return CreateComplexMorphism( complexes_cat, source, mors, range );
    
end );


BindGlobal( "BICOMPLEXES_EXTEND_BIADDITIVE_FUNCTOR", function( F, complexes, bicomplexes )
    local P, A, B, D, G, apply, double;
    P := SourceOfFunctor( F );
    if not IsCapProductCategory( P ) or Length( Components( P ) ) <> 2 then
        Error( "expected a functor on a product of two categories" );
    fi;
    A := RangeOfFunctor( F );
    B := bicomplexes( A );
    D := ProductCategory( List( Components( P ), complexes ) );
    G := CapFunctor( "Totalization of a biadditive functor", D, complexes( A ) );
    apply := { f, g } -> ApplyFunctor( F, ProductCategoryMorphism( P, [ f, g ] ) );
    double := function( pair )
        local X, Y;
        X := Components( pair )[1];
        Y := Components( pair )[2];
        # TotalComplex adds the two differentials. Supply the sign here
        # so the horizontal and vertical differentials anticommute.
        return CreateBicomplex( B, [
            { i, j } -> ApplyFunctor( F, ProductCategoryObject( P, [ X[i], Y[j] ] ) ),
            { i, j } -> apply( X^i, IdentityMorphism( Y[j] ) ),
            { i, j } -> (-1)^i * apply( IdentityMorphism( X[i] ), Y^j ),
            LowerBound( X ), UpperBound( X ), LowerBound( Y ), UpperBound( Y ) ] );
    end;
    AddObjectFunction( G, pair -> TotalComplex( double( pair ) ) );
    AddMorphismFunction( G, { S, pair, T } -> TotalComplexFunctorial( S,
        CreateBicomplexMorphism( B, double( Source( pair ) ),
            { i, j } -> apply( Components( pair )[1][i], Components( pair )[2][j] ),
            double( Range( pair ) ) ), T ) );
    return G;
end );

InstallMethod( ExtendBiadditiveFunctorToComplexesByCochains, [ IsCapFunctor ],
    F -> BICOMPLEXES_EXTEND_BIADDITIVE_FUNCTOR( F, ComplexesCategoryByCochains, BicomplexesCategoryByCochains ) );

InstallMethod( ExtendBiadditiveFunctorToComplexesByChains, [ IsCapFunctor ],
    F -> BICOMPLEXES_EXTEND_BIADDITIVE_FUNCTOR( F, ComplexesCategoryByChains, BicomplexesCategoryByChains ) );

InstallMethod( ExtendContravariantCovariantFunctorToComplexesByCochains, [ IsCapFunctor ],
  function( F )
    local signature, B, double, G;
    signature := InputSignature( F );
    if Length( signature ) <> 2 or not signature[1][2] or signature[2][2] then
        Error( "expected a binary functor contravariant only in the first variable" );
    fi;
    B := BicomplexesCategoryByCochains( RangeOfFunctor( F ) );
    double := function( Y, Z )
        return CreateBicomplex( B, [
            { i, k } -> ApplyFunctor( F, Y[-i], Z[k] ),
            { i, k } -> (-1)^(i+k+1) * ApplyFunctor( F, Y^(-i-1), IdentityMorphism( Z[k] ) ),
            { i, k } -> ApplyFunctor( F, IdentityMorphism( Y[-i] ), Z^k ),
            -UpperBound( Y ), -LowerBound( Y ), LowerBound( Z ), UpperBound( Z ) ] );
    end;
    G := CapFunctor( "Total Hom complex",
        List( signature, s -> [ ComplexesCategoryByCochains( s[1] ), s[2] ] ),
        ComplexesCategoryByCochains( RangeOfFunctor( F ) ) );
    AddObjectFunction( G, { Y, Z } -> TotalComplex( double( Y, Z ) ) );
    AddMorphismFunction( G, { S, f, g, T } -> TotalComplexFunctorial( S,
        CreateBicomplexMorphism( B, double( Range( f ), Source( g ) ),
            { i, k } -> ApplyFunctor( F, f[-i], g[k] ),
            double( Source( f ), Range( g ) ) ), T ) );
    return G;
end );
