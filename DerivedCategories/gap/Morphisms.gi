# SPDX-License-Identifier: GPL-2.0-or-later
# DerivedCategories: Derived categories of Abelian categories
#
# Implementations
#
##
InstallOtherMethod( CreateComplexMorphism,
          [ IsDerivedCategoryObject, IsHomotopyCategoryMorphism, IsDerivedCategoryObject ],
  
  { B, alpha, C } -> MorphismConstructor( B, [ IdentityMorphism( Source( alpha ) ), alpha ], C )
);

##
InstallOtherMethod( \/,
          [ IsHomotopyCategoryMorphism, IsDerivedCategory ],
  
  { alpha, derived_cat } -> CreateComplexMorphism( ObjectConstructor( derived_cat, Source( alpha ) ), alpha, ObjectConstructor( derived_cat, Range( alpha ) ) )
);

##
InstallMethod( DisplayString,
          [ IsDerivedCategoryMorphism ],
  
  function( alpha )
    local str;
    
    str := "The first morphism S <~~ X: \n\n";
    str := Concatenation( str, DisplayString( DefiningPairOfMorphisms( alpha )[1] ) );
    
    str := Concatenation( str, "\n\nThe second morphism X --> R: \n\n" );
    str := Concatenation( str, DisplayString( DefiningPairOfMorphisms( alpha )[2] ) );
    
    return Concatenation( str, "\n\nA morphism in ", Name( CapCategory( alpha ) ), " defined by the pair S <~~ X --> R displayed above\n" );
    
end );

##
InstallMethod( LaTeXOutput,
        [ IsDerivedCategoryMorphism ],
        
  function( phi )
    local pair, q, r, l, u;
    
    pair := DefiningPairOfMorphisms( phi );
    
    q := pair[1];
    r := pair[2];
    
    l := Minimum(
            [
              LowerBound( Range( q ) ),
              LowerBound( Source( q ) ),
              LowerBound( Range( r ) )
            ]
          );
    
    u := Maximum(
            [
              UpperBound( Range( q ) ),
              UpperBound( Source( q ) ),
              UpperBound( Range( r ) )
            ]
          );
    
    return LaTeXOutput( phi, l, u );
    
end );

##
InstallOtherMethod( LaTeXOutput,
        [ IsDerivedCategoryMorphism, IsInt, IsInt ],
        
  function( phi, l, u )
    local pair, f, g, s, i;
    
    pair := DefiningPairOfMorphisms( phi );
    
    f := pair[1];
    g := pair[2];
    
    s := Concatenation( "\\begin", LATEX_LBRACE, "array", LATEX_RBRACE, LATEX_LBRACE, "ccccc", LATEX_RBRACE, "\n " );
    
    s := Concatenation(
            s,
            LaTeXOutput( Range( f )[ u ] ),
            "&\\leftarrow\\phantom", LATEX_LBRACE, "-", LATEX_RBRACE, LATEX_LBRACE,
            LaTeXOutput( f[ u ] : OnlyDatum := true ),
            LATEX_RBRACE, "\\phantom", LATEX_LBRACE, "-", LATEX_RBRACE, "-&", LATEX_LBRACE,
            LaTeXOutput( Source( f )[ u ] ),
            LATEX_RBRACE, "&-\\phantom", LATEX_LBRACE, "-", LATEX_RBRACE, LATEX_LBRACE,
            LaTeXOutput( g[ u ] : OnlyDatum := true ),
            LATEX_RBRACE, "\\phantom", LATEX_LBRACE, "-", LATEX_RBRACE, "\\rightarrow&", LATEX_LBRACE,
            LaTeXOutput( Range( g )[ u ] ),
            LATEX_RBRACE, "\n \\\\ \n"
          );
    
    for i in Reversed( [ l .. u - 1 ] ) do
      
      s := Concatenation(
              s,
              " \\uparrow_", LATEX_LBRACE, "\\phantom", LATEX_LBRACE, String( i ), LATEX_RBRACE, LATEX_RBRACE,
              "&&",
              " \n \\uparrow_", LATEX_LBRACE, "\\phantom", LATEX_LBRACE, String( i ), LATEX_RBRACE, LATEX_RBRACE,
              "&&",
              " \n \\uparrow_", LATEX_LBRACE, "\\phantom", LATEX_LBRACE, String( i ), LATEX_RBRACE, LATEX_RBRACE,
              "\n \\\\ \n "
            );
      
      s := Concatenation(
              s,
              LaTeXOutput( Range( f ) ^ i : OnlyDatum := true ),
              "&&",
              LaTeXOutput( Source( f ) ^ i : OnlyDatum := true ),
              "&&",
              LaTeXOutput( Range( g ) ^ i : OnlyDatum := true ),
              "\n \\\\ \n "
            );
      
      s := Concatenation(
              s,
              "\\vert_", LATEX_LBRACE, String( i ), LATEX_RBRACE, " ",
              "&&",
              "\\vert_", LATEX_LBRACE, String( i ), LATEX_RBRACE, " ",
              "&&",
              "\\vert_", LATEX_LBRACE, String( i ), LATEX_RBRACE, " ",
              "\n \\\\ \n "
            );
      
      s := Concatenation(
            s,
            LaTeXOutput( Range( f )[ i ] ),
            "&\\leftarrow\\phantom", LATEX_LBRACE, "-", LATEX_RBRACE,
            LaTeXOutput( f[ i ] : OnlyDatum := true ),
            "\\phantom", LATEX_LBRACE, "-", LATEX_RBRACE, "-&",
            LaTeXOutput( Source( f )[ i ] ),
            "&-\\phantom", LATEX_LBRACE, "-", LATEX_RBRACE, LATEX_LBRACE,
            LaTeXOutput( g[ i ] : OnlyDatum := true ),
            LATEX_RBRACE, "\\phantom", LATEX_LBRACE, "-", LATEX_RBRACE, "\\rightarrow&",
            LaTeXOutput( Range( g )[ i ] ),
            "\n \\\\ \n "
          );
    
    od;
    
    s := Concatenation( s, "\\end", LATEX_LBRACE, "array", LATEX_RBRACE );
    
    return s;
    
end );


# Good truncation at l, strictly below the source and all targets.
# Maps and homotopies to these targets only see this finite segment.
InstallMethodWithCache( DERIVED_FINITE_AUGMENTATION, [ IsHomotopyCategoryByCochainsObject, IsInt ],
  function( X, l )
    local K, u, q, P, C;
    K := CapCategory( X );
    u := UpperBound( X );
    if u < l then
        return IdentityMorphism( X );
    fi;
    if not IsInt( u ) then
        Error( "finite augmentation requires a bounded-above source" );
    fi;
    q := QuasiIsomorphismFromProjectiveResolution( X, false );
    P := Source( q );
    C := CreateComplex( K, Concatenation( [ CokernelColift( P^(l-1), P^l ) ],
        List( [ l+1 .. u-1 ], i -> P^i ) ), l );
    return CreateComplexMorphism( K, C, List( [ l+1 .. u ], i -> q[i] ), l+1, X );
end );

# Return a quasi-isomorphism for zero, false for a certified nonzero
# map, and fail when the finite decision procedure is unavailable.
InstallGlobalFunction( DERIVED_ZERO_WITNESS,
  function( f )
    local X, Y, K, A, l, u, e;
    X := Source( f );
    Y := Range( f );
    K := CapCategory( X );
    A := DefiningCategory( K );
    if IsZeroForMorphisms( K, f ) then
        return IdentityMorphism( X );
    elif IsExact( UnderlyingCell( Y ) ) then
        return DomainMorphismByInverseRotationAxiom( f );
    elif IsExact( UnderlyingCell( X ) ) then
        return UniversalMorphismFromZeroObject( X );
    fi;

    # A null homotopy on a bounded-above projective resolution descends
    # to its good truncation below both complexes. In degree l the
    # augmentation and homotopy vanish. Only finitely many lazy terms
    # are evaluated, even for infinite projective dimension.
    l := Minimum( LowerBound( X ), LowerBound( Y ) ) - 1;
    u := UpperBound( X );
    if not IsInt( l ) or not IsInt( u ) or not CanCompute( A, "SomeProjectiveObject" )
       or not CanCompute( A, "EpimorphismFromSomeProjectiveObject" ) then
        return fail;
    fi;
    e := DERIVED_FINITE_AUGMENTATION( X, l );
    if IsZeroForMorphisms( K, PreCompose( e, f ) ) then
        return e;
    fi;
    # Conversely, if f vanishes after localization then its pullback
    # to the bounded-above projective resolution is null-homotopic.
    # Since the homotopy descends to C, this negative test is decisive.
    return false;
end );

InstallMethod( QuasiIsomorphismMakingMorphismZeroUpToHomotopyOrFail,
  [ IsHomotopyCategoryByCochainsMorphism ],
  function( f )
    local e;
    e := DERIVED_ZERO_WITNESS( f );
    if IsIdenticalObj( e, false ) then
        return fail;
    fi;
    return e;
end );
