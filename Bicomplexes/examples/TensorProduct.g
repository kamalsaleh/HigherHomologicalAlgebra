# SPDX-License-Identifier: GPL-2.0-or-later
#! @Chapter Examples
#! @Section Totalization of a tensor product
#! Form two complexes with invertible differentials. Their tensor product
#! has a nonzero identity on complexes, which vanishes modulo homotopy.
#! @Example
LoadPackage( "Bicomplexes", false );;
LoadPackage( "LinearAlgebraForCAP", false );;
A := MatrixCategory( HomalgFieldOfRationals() );;
P := ProductCategory( [ A, A ] );;
F := CapFunctor( "Tensor product", P, A );;
AddObjectFunction( F, x -> TensorProductOnObjects( A, Components( x )[1], Components( x )[2] ) );
AddMorphismFunction( F, { s, f, t } -> TensorProductOnMorphismsWithGivenTensorProducts(
    A, s, Components( f )[1], Components( f )[2], t ) );
TensorOfIdentities := function( G )
    local K, f, x, y, pair, m;
    K := RangeOfFunctor( G );
    f := 2 * IdentityMorphism( 2 / A );
    x := CreateComplex( K, [ f ], -1 );
    y := CreateComplex( K, [ f ], 0 );
    pair := ProductCategoryMorphism( SourceOfFunctor( G ), [ IdentityMorphism( x ), IdentityMorphism( y ) ] );
    m := ApplyFunctor( G, pair );
    Assert( 0, IsWellDefined( Source( m ) ) and IsWellDefined( m ) );
    Assert( 0, IsCongruentForMorphisms( m, IdentityMorphism( Source( m ) ) ) );
    return m;
end;;
tensor := ExtendBiadditiveFunctorToComplexesByCochains( F );;
IsZeroForMorphisms( TensorOfIdentities( tensor ) );
#! false
#! @EndExample
