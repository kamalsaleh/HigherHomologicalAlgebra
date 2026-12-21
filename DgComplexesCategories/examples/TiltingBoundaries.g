# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section Retaining a contracting homotopy
#! A stalk plus a disk is tilting. The tilted endomorphisms have a
#! nonzero boundary in degree zero and a primitive in degree minus one.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
V := CategoryOfRows( HomalgFieldOfRationals( ) );;
dg := DgCochainComplexCategory( V );;
u := CategoryOfRowsObject( V, 1 );;
disk := DgCochainComplex( dg, [ IdentityMorphism( u ) ], -1 );;
s := DgCochainComplex( dg, [ UniversalMorphismIntoZeroObject( u ) ], 0 );;
T := AsDgCochainComplex( DirectSum( List( [ s, disk ], AsCochainComplex ) ) );;
C := DgTiltingCategoryOrFail( T );;
D := SourceOfFunctor( DgTiltingEmbeddings( C )[2] );;
t := SetOfObjectsOfCategory( D )[1];;
B := BasisOfExternalHom( t, t );;
List( B, DegreeOfHomogeneousMorphismOrFail );
#! [ 0, 0, 0, -1, -1 ]
h := Last( B );; b := DifferentialOfMorphism( h );;
not IsZeroForMorphisms( b ) and IsClosedDgMorphism( b );
#! true
R := DgTiltingRealization( D );;
RespectsDgStructureOnMorphism( R, h + b ) and IdentityMorphism( t ) = B[1];
#! true
ForAll( Cartesian( B, B ), pair -> ApplyFunctor( R, PreCompose( pair[1], pair[2] ) ) =
    PreCompose( ApplyFunctor( R, pair[1] ), ApplyFunctor( R, pair[2] ) ) );
#! true
DgFormalityZigzagOrFail( DgEndomorphismAlgebra( T ) ) <> fail;
#! true
shift := DgCochainComplex( dg, [ UniversalMorphismIntoZeroObject( u ) ], 1 );;
DgTiltingCategoryOrFail( [ u ], [ s, shift ] ) = fail;
#! true
#! @EndExample
