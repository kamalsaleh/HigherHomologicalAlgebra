# SPDX-License-Identifier: GPL-2.0-or-later
# DgComplexesCategories: Category of graded (co)chain complexes of an additive category
#
# Implementations
#

##
InstallOtherMethodForCompilerForCAP( DgCochainComplexMorphism,
            [ IsDgCochainComplexCategory, IsDgCochainComplex, IsDgCochainComplex, IsList, IsList ],

  { dgCh_cat, S, R, data, bounds } ->
      MorphismConstructor( dgCh_cat, S, NTuple( 4, data[1], data[2], bounds[1], bounds[2] ), R )
);

##
InstallOtherMethod( DgCochainComplexMorphism,
        [ IsDgCochainComplex, IsDgCochainComplex, IsInt, IsZFunction, IsInt, IsInt ],
        
  { S, R, degree, morphisms, lower_bound, upper_bound } -> DgCochainComplexMorphism( CapCategory( S ), S, R, [ degree, morphisms ], [ lower_bound, upper_bound ] )
);

##
InstallOtherMethodForCompilerForCAP( DgCochainComplexMorphism,
            [ IsDgCochainComplexCategory, IsDgCochainComplex, IsDgCochainComplex, IsList ],
        
  { dgCh_cat, S, R, data } -> DgCochainComplexMorphism( dgCh_cat, S, R, data,
      Pair( Minimum( LowerBoundOfDgComplex( S ), LowerBoundOfDgComplex( R ) ),
            Maximum( UpperBoundOfDgComplex( S ), UpperBoundOfDgComplex( R ) ) ) )
);

##
InstallMethod( DgCochainComplexMorphism,
        [ IsDgCochainComplex, IsDgCochainComplex, IsInt, IsZFunction ],

  { S, R, degree, morphisms } ->
      DgCochainComplexMorphism( CapCategory( S ), S, R, Pair( degree, morphisms ) )
);

##
InstallOtherMethodForCompilerForCAP( DgCochainComplexMorphism,
        [ IsDgCochainComplexCategory, IsDgCochainComplex, IsDgCochainComplex, IsInt, IsDenseList, IsInt ],
        
  function( dgCh_cat, S, R, degree, mors, lower_bound )
    local z_func;
    
    z_func :=
      AsZFunction(
        function( i )
          if i >= lower_bound and i <= lower_bound + Length( mors ) - 1 then
              return mors[i - lower_bound + 1];
          else
              return ZeroMorphism( UnderlyingCategory( dgCh_cat ), S[i], R[i + degree] );
          fi;
    end );
    
    return DgCochainComplexMorphism( dgCh_cat, S, R, Pair( degree, z_func ), Pair( lower_bound, lower_bound + Length( mors ) - 1 ) );
    
end );


##
InstallOtherMethod( DgCochainComplexMorphism,
        [ IsDgCochainComplex, IsDgCochainComplex, IsInt, IsDenseList, IsInt ],
        
        { S, R, degree, mors, lower_bound } -> DgCochainComplexMorphism( CapCategory( S ), S, R, degree, mors, lower_bound )
);


##
InstallMethod( Differential,
          [ IsDgCochainComplexMorphism ],
          
  phi -> DgCochainComplexMorphism(
                CapCategory( phi ),
                Source( phi ),
                Range( phi ),
                Pair(
                  DegreeOfDgComplexMorphism( phi ) + 1,
                  AsZFunction(
                    i -> PreCompose(
                        Source( phi )^i,
                        phi[i + 1] ) - (-1)^DegreeOfDgComplexMorphism( phi ) * PreCompose( phi[i], Range( phi )^( i + DegreeOfDgComplexMorphism( phi ) ) )
                  ) )
          )
);

##
InstallMethod( IsClosedDgComplexMorphism,
            [ IsDgComplexMorphism ],
            
  function( phi )
    local D_phi;
    
    D_phi := Differential( phi );
    
    # The source differential can reach the first component from one degree below.
    return ForAll( [ LowerBoundOfDgComplexMorphism( phi ) - 1 .. UpperBoundOfDgComplexMorphism( phi ) ], i -> IsZeroForMorphisms( D_phi[ i ] ) );
end );

##
InstallMethod( IsExactDgComplexMorphism,
            [ IsDgComplexMorphism ],
          
  function( phi )
    local eta;
    
    eta := HomStructure( phi );
    
    return IsZeroForMorphisms( PreCompose( eta[0], CokernelProjection( Range( eta )^( DegreeOfDgComplexMorphism(eta) - 1 ) ) ) );
    
end );

##
InstallMethod( WitnessForExactnessOfDgComplexMorphism,
            [ IsDgComplexMorphism ],
            
  function( phi )
    local range_cat, degree_eta, B, C, h_BC, l, m, eta, zeta;
    
    # The lift takes place in the ground category of the Hom complex.
    range_cat := UnderlyingCategory( RangeCategoryOfHomomorphismStructure( CapCategory( phi ) ) );
    
    if not ( HasIsAbelianCategoryWithEnoughProjectives( range_cat ) and IsAbelianCategoryWithEnoughProjectives( range_cat ) ) then
        TryNextMethod( );
    fi;
    
    
    B := Source( phi );
    C := Range( phi );
    
    h_BC := HomStructure( B, C );
    eta := HomStructure( phi );
    degree_eta := DegreeOfDgComplexMorphism( eta );
    
    l := LiftAlongMonomorphism( ImageEmbedding( h_BC ^ ( degree_eta - 1 ) ), eta[ 0 ] );
    m := ProjectiveLift( l, CoastrictionToImage( h_BC ^ ( degree_eta - 1 ) ) );
    
    zeta := DgCochainComplexMorphism( Source( eta ), Range( eta ), degree_eta - 1, [ m ], 0 );
    
    return HomStructure( B, C, zeta );
    
end );

##
InstallMethod( IsClosedDgComplexMorphismInDegreeZero,
            [ IsDgComplexMorphism ],
          
    phi -> DegreeOfDgComplexMorphism( phi ) = 0 and IsClosedDgComplexMorphism( phi )
);

##
InstallMethod( IsExactDgComplexMorphismInDegreeZero,
            [ IsDgComplexMorphism ],
    
    phi -> DegreeOfDgComplexMorphism( phi ) = 0 and IsExactDgComplexMorphism( phi )
);

##
InstallMethod( MorphismAtOp,
            [IsDgComplexMorphism, IsInt ],

  { phi, i } -> Morphisms( phi )[i ]
);

##
InstallMethod( \[\], [IsDgComplexMorphism, IsInt ], MorphismAt );

##
InstallMethod( \*,
            [ IsRingElement and IsRat, IsDgCochainComplexMorphism ],
            
    { r, phi } -> DgCochainComplexMorphism(
                            CapCategory( phi ),
                            Source( phi ),
                            Range( phi ),
                            [ DegreeOfDgComplexMorphism( phi ), AsZFunction( i -> r * phi[i] ) ]
                        )
);

##
InstallMethod( AdditiveInverse,
            [ IsDgCochainComplexMorphism ],
            
    phi -> DgCochainComplexMorphism(
                            CapCategory( phi ),
                            Source( phi ),
                            Range( phi ),
                            [ DegreeOfDgComplexMorphism( phi ), AsZFunction( i -> AdditiveInverse( phi[i] ) ) ]
                        )
);

##
InstallMethod( \+,
            [ IsDgCochainComplexMorphism, IsDgCochainComplexMorphism ],

    function ( phi, psi )
        if not IsIdenticalObj( CapCategory( phi ), CapCategory( psi ) )
           or DegreeOfDgComplexMorphism( phi ) <> DegreeOfDgComplexMorphism( psi )
           or Source( phi ) <> Source( psi ) or Range( phi ) <> Range( psi ) then
            Error( "expected parallel maps of equal degree, use TotalDgMorphism for mixed sums" );
        fi;
        return DgCochainComplexMorphism( CapCategory( phi ), Source( phi ), Range( phi ),
            Pair( DegreeOfDgComplexMorphism( phi ), ApplyMap( [ Morphisms( phi ), Morphisms( psi ) ],
                { a, b } -> a + b ) ) );
    end
);

##
InstallMethod( \-,
            [ IsDgCochainComplexMorphism, IsDgCochainComplexMorphism ],

    { phi, psi } -> phi + AdditiveInverse( psi )
);

##
InstallMethod( ViewObj,
            [IsDgComplexMorphism ],

  function( phi )

    if HasLowerBoundOfDgComplexMorphism( phi ) and HasUpperBoundOfDgComplexMorphism( phi ) then

      Print(
        "<A morphism in ",
        Name( CapCategory( phi ) ),
        " of degree ", String( DegreeOfDgComplexMorphism( phi ) ), " with lower bound ",
        LowerBoundOfDgComplexMorphism( phi ),
        " and upper bound ",
        UpperBoundOfDgComplexMorphism( phi ), ">"
        );

    elif HasLowerBoundOfDgComplexMorphism( phi ) then

      Print(
        "<A morphism in ",
        Name( CapCategory( phi ) ),
        " of degree ", String( DegreeOfDgComplexMorphism( phi ) ), " with lower bound ",
        LowerBoundOfDgComplexMorphism( phi ), ">"
        );

    elif HasUpperBoundOfDgComplexMorphism( phi ) then

      Print(
        "<A morphism in ",
        Name( CapCategory( phi ) ),
        " of degree ", String( DegreeOfDgComplexMorphism( phi ) ), " with upper bound ",
        UpperBoundOfDgComplexMorphism( phi ), ">"
        );

    else

      TryNextMethod( );

    fi;

end );

##
InstallMethod( Display,
            [IsDgComplexMorphism, IsInt, IsInt ],

  function( phi, m, n )
    local i;

    for i in Reversed( [m .. n] ) do

      Print( Concatenation( "== ", String( i ), " =======================" ) );
      Print( "\n" );
      Display( phi[i] );
      Print( "\n" );

    od;

    Print( "\nA morphism in ", Name( CapCategory( phi ) ), " of degree ", String( DegreeOfDgComplexMorphism( phi ) ), " given by the above data\n" );

end );

##
InstallMethod( Display,
            [IsDgComplexMorphism ],

  function( phi )

    if HasLowerBoundOfDgComplexMorphism( phi ) and HasUpperBoundOfDgComplexMorphism( phi ) then
        Display( phi, LowerBoundOfDgComplexMorphism( phi ), UpperBoundOfDgComplexMorphism( phi ) );
    else
        TryNextMethod( );
    fi;

end );

##
InstallMethod( LaTeXOutput,
        [ IsDgCochainComplexMorphism ],
        
  function( phi )
    local arrow, l, u, latex_string, i, OnlyDatum;
    
    if DegreeOfDgComplexMorphism( phi ) > 0 then
        arrow := "{}^{\\nearrow}";
    elif DegreeOfDgComplexMorphism( phi ) < 0 then
        arrow := "{}_{\\searrow}";
    else
        arrow := "\\rightarrow";
    fi;
    
    l := Minimum( LowerBoundOfDgComplex( Source( phi ) ), LowerBoundOfDgComplex( Range( phi ) ) );
    u := Maximum( UpperBoundOfDgComplex( Source( phi ) ), UpperBoundOfDgComplex( Range( phi ) ) );
    
    OnlyDatum := ValueOption( "OnlyDatum" );
    
    if OnlyDatum = true then
      
      latex_string := "\\begin{array}{lc}\n ";
      
      for i in Reversed( [ l .. u ] ) do
        
        latex_string := Concatenation( latex_string, "\\\\ \n", String( i ), ": &", LaTeXOutput( phi[ i ] : OnlyDatum := false ), " \\\\ \n " );
        
      od;
      
    else
      
      latex_string := "\\begin{array}{ccc}\n ";
      
      latex_string := Concatenation(
              latex_string,
              LaTeXOutput( Source( phi )[ u ] ),
              "&-{",
              LaTeXOutput( phi[ u ] : OnlyDatum := true ),
              "}", arrow,"&",
              LaTeXOutput( Range( phi )[ u ] ),
              "\n \\\\ \n"
            );
            
      for i in Reversed( [ l .. u - 1 ] ) do
        
        latex_string := Concatenation(
                latex_string,
                " \\uparrow_{\\phantom{", String( i ), "}}",
                "&&",
                " \n \\uparrow_{\\phantom{", String( i ), "}}",
                "\n \\\\ \n "
              );
              
        latex_string := Concatenation(
                latex_string,
                LaTeXOutput( Source( phi ) ^ i : OnlyDatum := true ),
                "&&",
                LaTeXOutput( Range( phi ) ^ i : OnlyDatum := true ),
                "\n \\\\ \n "
              );
              
        latex_string := Concatenation(
                latex_string,
                "\\vert_{", String( i ), "} ",
                "&&",
                "\\vert_{", String( i ), "} ",
                "\n \\\\ \n "
              );
              
        latex_string := Concatenation(
              latex_string,
              LaTeXOutput( Source( phi )[ i ] ),
              "&-{",
              LaTeXOutput( phi[ i ] : OnlyDatum := true ),
              "}", arrow,"&",
              LaTeXOutput( Range( phi )[ i ] ),
              "\n \\\\ \n "
            );
            
      od;
      
    fi;
    
    return Concatenation( latex_string, "\\end{array}" );
    
end );
