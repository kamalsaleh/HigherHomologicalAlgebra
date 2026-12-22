#! @Chapter Examples and Tests

#! @Section Self-enriched DG complexes

#! For rows over the rationals the DG Hom complex belongs to the same category.
#! We verify using the disk complex (all its differentials are zero except one differential is the identity morphism).
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
V := CategoryOfRows( HomalgFieldOfRationals( ) );;
dg := DgCochainComplexCategory( V : FinalizeCategory := false );;
not IsFinalized( dg );
#! true
Finalize( dg );;
IsFinalized( dg );
#! true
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
ObjectConstructor( dg, ObjectDatum( disk ) ) = disk;
#! true
h := WitnessForExactnessOfDgComplexMorphism( e );;
MorphismConstructor( dg, disk, MorphismDatum( h ), disk ) = h;
#! true
DgCochainComplexMorphism( disk, disk, -1, Morphisms( h ) ) = h;
#! true
c := DgCochainComplex( dg, Differentials( disk ) );;
r := ObjectConstructor( dg, ObjectDatum( c ) );;
not HasLowerBoundOfDgComplex( r ) and not HasUpperBoundOfDgComplex( r ) and r^0 = u;
#! true
#! @EndExample
