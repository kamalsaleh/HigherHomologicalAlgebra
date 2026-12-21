#! @Chapter Examples and Tests

#! @Section Self-enriched DG complexes

#! For rows over the rationals the DG Hom complex belongs to the same category.
#! We verify using the disk complex (all its differentials are zero except one differential is the identity morphism).
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
V := CategoryOfRows( HomalgFieldOfRationals( ) );;
dg := DgCochainComplexCategory( V );;
IsIdenticalObj( RangeCategoryOfHomomorphismStructure( dg ), dg );
#! true
u := IdentityMorphism( CategoryOfRowsObject( V, 1 ) );;
disk := DgCochainComplex( dg, [ u ], 0 );;
e := IdentityMorphism( disk );;
hc := HomStructure( disk, disk );;
IsIdenticalObj( CapCategory( hc ), dg );
#! true
HomStructure( e, e ) = IdentityMorphism( hc );
#! true
HomStructure( disk, disk, HomStructure( e ) ) = e;
#! true
IsExactDgComplexMorphism( e );
#! true
Differential( WitnessForExactnessOfDgComplexMorphism( e ) ) = e;
#! true
#! @EndExample
