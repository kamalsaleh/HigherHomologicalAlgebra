# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section A degree minus one generator and its derivative
#! The normalized derivative sends x to the identity and has total degree two.
#! Its bracket acts as an odd derivation, including on zero-input classes.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
C := PresentedDgCategory( [ "V" ], [ [ "x", [ 1, 1 ], -1 ] ],
    [ [ "d", "x", [] ], [ "zero", [ [ 1, [ "x", "x" ] ] ] ] ] );;
K := DgHochschildCochains( C, 6 );;
U := CategoryOfRowsObject( UnderlyingCategory( CapCategory( K ) ), 1 );;
v := DgGenerator( C, "V" );; x := DgGenerator( C, "x" );;
co := { n, w, b } -> BasisOfExternalHom( U, K[n] )[Position(
    DgHochschildBasisLabels( C, 6, n ), [ v, w, b ] )];;
cls := { n, w, b } -> DgHochschildClassOrFail( C, 6, n, co( n, w, b ) );;
z := cls( -1, [], x );; e := cls( 0, [], IdentityMorphism( v ) );;
d := cls( 2, [ x ], IdentityMorphism( v ) );;
cup := { m, f, n, g } -> DgHochschildCupProductOnCohomologyOrFail( C, 6, m, f, n, g );;
br := { m, f, n, g } -> DgGerstenhaberBracketOnCohomologyOrFail( C, 6, m, f, n, g );;
br( 2, d, -1, z ) = e and br( -1, z, 2, d ) = -e;
#! true
h := cup( -1, z, 2, d );;
h = cup( 2, d, -1, z ) and br( 2, d, 1, h ) = d;
#! true
dd := cup( 2, d, 2, d );;
not IsZeroForMorphisms( dd ) and br( 4, dd, -1, z ) = 2*d;
#! true
br( 2, d, 0, cup( -1, z, 1, h ) ) = cup( 0, e, 1, h ) - cup( -1, z, 2, d );
#! true
#! @EndExample
