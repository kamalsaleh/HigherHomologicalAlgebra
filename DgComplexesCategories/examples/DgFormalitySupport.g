# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section When the concentration criterion fails
#! Two adjacent stalks have zero differential. Their endomorphism algebra is formal, but both arrows to and from the truncation lose cohomology.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
V := CategoryOfRows( HomalgFieldOfRationals( ) );;
dg := DgCochainComplexCategory( V );;
u := IdentityMorphism( CategoryOfRowsObject( V, 1 ) );;
U := Source( u );;
stalk := n -> DgCochainComplex( dg, [ UniversalMorphismIntoZeroObject( U ) ], n );;
single := DgEndomorphismAlgebra( stalk( 0 ) );;
ForAll( DgFormalityZigzagOrFail( single ), IsQuasiIsomorphism );
#! true
pair := DirectSum( List( [ 0, 1 ], n -> AsCochainComplex( stalk( n ) ) ) );;
alg := DgEndomorphismAlgebra( AsDgCochainComplex( pair ) );;
C := AsCochainComplex( DgAlgebraComplex( alg ) );;
CohomologySupport( C ) = [ -1, 0, 1 ];
#! true
DgFormalityZigzagOrFail( alg ) = fail;
#! true
inc := DgTruncationInclusion( alg );;
pi := DgProjectionOntoH0( alg );;
not IsQuasiIsomorphism( inc ) and not IsQuasiIsomorphism( pi );
#! true
IsIsomorphism( CohomologyFunctorialAt( inc, -1 ) );
#! true
IsIsomorphism( CohomologyFunctorialAt( pi, 0 ) );
#! true
#! @EndExample
