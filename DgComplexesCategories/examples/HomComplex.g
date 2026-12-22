
#! @Chapter Examples and Tests

#! @Section Cochain maps as degree-zero cycles

#! Compare the full DG Hom complex with ordinary cochain maps over the rationals.

#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
V := CategoryOfRows( HomalgFieldOfRationals( ) );;
dg := DgCochainComplexCategory( V );;
ch := ComplexesCategoryByCochains( V );;
U := CategoryOfRowsObject( V, 1 );;
W := CategoryOfRowsObject( V, 2 );;
i := InjectionOfCofactorOfDirectSum( [ U, U ], 1 );;
a := DgCochainComplex( dg, [ i ], -1 );;
b := DgCochainComplex( dg, [ IdentityMorphism( W ) ], -1 );;
hc := HomStructure( a, b );;
hc[-1] = CategoryOfRowsObject( V, 4 ) 
    and hc[0] = CategoryOfRowsObject( V, 6 ) and hc[1] = W;
#! true
IsZeroForMorphisms( PreCompose( hc^(-1), hc^0 ) );
#! true
ca := CreateComplex( ch, Differentials( a ), -1, 0 );;
cb := CreateComplex( ch, Differentials( b ), -1, 0 );;
KernelObject( hc^0 ) = HomStructure( ca, cb );
#! true
f := DgCochainComplexMorphism( a, b, 0, [ i, IdentityMorphism( W ) ], -1 );;
IsClosedDgComplexMorphism( f )
    and IsZeroForMorphisms( PreCompose( HomStructure( f )[0], hc^0 ) );
#! true
HomStructure( a, b, HomStructure( f ) ) = f;
#! true
#! @EndExample
