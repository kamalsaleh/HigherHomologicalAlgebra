# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section The Euler derivation of the dual numbers
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
C := PresentedDgCategory( [ "V" ], [ [ "x", [ 1, 1 ], 0 ] ],
    [ [ "d", "x", [] ], [ "zero", [ [ 1, [ "x", "x" ] ] ] ] ] );;
K := DgHochschildCochains( C, 4 );;
U := CategoryOfRowsObject( UnderlyingCategory( CapCategory( K ) ), 1 );;
v := DgGenerator( C, "V" );; x := DgGenerator( C, "x" );;
e := IdentityMorphism( v );;
co := { n, b } -> BasisOfExternalHom( U, K[n] )[Position( DgHochschildBasisLabels( C, 4, n ),
    [ v, ListWithIdenticalEntries( n, x ), b ] )];;
cls := { n, f } -> DgHochschildClassOrFail( C, 4, n, f );;
cup := { m, f, n, g } -> DgHochschildCupProductOnCohomologyOrFail( C, 4, m, f, n, g );;
br := { m, f, n, g } -> DgGerstenhaberBracketOnCohomologyOrFail( C, 4, m, f, n, g );;
z := cls( 0, co( 0, x ) );; d := cls( 1, co( 1, x ) );; t := cls( 2, co( 2, e ) );;
br( 1, d, 0, z ) = z and br( 1, d, 2, t ) = -2*t;
#! true
cls( 1, co( 1, e ) ) = fail;
#! true
w := DgHochschildCupProduct( C, 4, 0, co( 0, x ), 2, co( 2, e ) );;
not IsZeroForMorphisms( w ) and IsZeroForMorphisms( cup( 0, z, 2, t ) );
#! true
cls( 2, co( 2, e ) + w ) = t;
#! true
dt := cup( 1, d, 2, t );;
not IsZeroForMorphisms( dt ) and dt = cup( 2, t, 1, d );
#! true
br( 1, d, 3, dt ) = -2*dt;
#! true
cup( 2, t, 2, t ) = fail;
#! true
#! @EndExample
