# SPDX-License-Identifier: GPL-2.0-or-later

AddDerivationToCAP( NonZeroDegreesOfMorphism,
    "Discard zero projections from the degree hull",
    [ [ DegreeHullOfMorphism, 1 ], [ HomogeneousComponentOfMorphism, 2 ], [ IsZeroForMorphisms, 2 ] ],
    { C, f } -> Filtered( DegreeHullOfMorphism( C, f ),
        n -> not IsZeroForMorphisms( C, HomogeneousComponentOfMorphism( C, f, n ) ) )
    : CategoryFilter := IsZGradedCategory );

AddDerivationToCAP( IsHomogeneousMorphism,
    "A homogeneous morphism has at most one nonzero projection",
    [ [ NonZeroDegreesOfMorphism, 1 ] ],
    { C, f } -> Length( NonZeroDegreesOfMorphism( C, f ) ) <= 1
    : CategoryFilter := IsZGradedCategory );

AddDerivationToCAP( GradingInvolution,
    "Sum the projections with the parity sign",
    [ [ DegreeHullOfMorphism, 1 ], [ HomogeneousComponentOfMorphism, 2 ],
      [ AdditiveInverseForMorphisms, 2 ], [ SumOfMorphisms, 1 ] ],
  function ( C, f )
    local signed;
    signed := function ( n )
        local p;
        p := HomogeneousComponentOfMorphism( C, f, n );
        if IsOddInt( n ) then
            return AdditiveInverseForMorphisms( C, p );
        fi;
        return p;
    end;
    return SumOfMorphisms( C, Source( f ), List( DegreeHullOfMorphism( C, f ), signed ), Range( f ) );
end : CategoryFilter := IsZGradedCategory );

AddDerivationToCAP( IsClosedDgMorphism,
    "Test the differential for zero",
    [ [ DifferentialOfMorphism, 1 ], [ IsZeroForMorphisms, 1 ] ],
    { C, f } -> IsZeroForMorphisms( C, DifferentialOfMorphism( C, f ) )
    : CategoryFilter := IsDgCategory );

InstallMethod( DegreeOfHomogeneousMorphismOrFail, [ IsCapCategoryMorphism ],
  function ( f )
    local degrees;
    degrees := NonZeroDegreesOfMorphism( f );
    if Length( degrees ) = 1 then
        return degrees[1];
    fi;
    return fail;
end );
