# SPDX-License-Identifier: GPL-2.0-or-later
# Independent reference for the benchmarks and regression tests.
# Invert Hom(S,G(Y)) -> Hom(F(S),Y), h |-> F(h) followed by epsilon_Y.
# This works on a non-full sequence too: epsilon_Y need not be invertible.
TransposeByHomBasis := function( seq, S, R, f )
    local F, K, H, epsilon, basis, images, coefficients;

    F := ConvolutionFunctor( seq );
    K := RangeOfFunctor( F );
    H := SourceOfFunctor( F );
    if IsZeroForMorphisms( K, f ) then
        return ZeroMorphism( H, S, R );
    fi;
    epsilon := IsomorphismFromConvolutionOfExceptionalReplacement( seq, Range( f ) );
    basis := BasisOfExternalHom( H, S, R );
    images := List( basis, h -> PreCompose( K, ApplyFunctor( F, h ), epsilon ) );
    if Length( images ) <> DimensionOfExternalHom( K, Source( f ), Range( f ) ) or
       Length( BasisOfSpanOfMorphisms( K, Source( f ), Range( f ), images ) ) <> Length( images ) then
        Error( "the convolution pairing is not an isomorphism" );
    fi;
    coefficients := CoefficientsOfMorphismModuloSubspace( K, f, [], images );
    return LinearCombinationOfMorphisms( H, S, coefficients, basis, R );
end;;
