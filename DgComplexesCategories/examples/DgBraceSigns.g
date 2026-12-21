# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section Differential compatibility on a positive DG loop
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
loops := [ [ "x", [ "V", "V" ], 1 ] ];;
rels := [ [ "d", "x", [ [ 1, [ "x", "x" ] ] ] ],
          [ "zero", [ [ 1, [ "x", "x", "x" ] ] ] ] ];;
P := PresentedDgCategory( [ "V" ], loops, rels );;
v := DgGenerator( P, "V" );;
x := DgGenerator( P, "x" );;
K := DgHochschildCochains( P, 3 );;
U := CategoryOfRowsObject( UnderlyingCategory( CapCategory( K ) ), 1 );;
co := { n, w, b } -> BasisOfExternalHom( U, K[n] )[Position(
    DgHochschildBasisLabels( P, 3, n ), [ v, w, b ] )];;
cup := { m, f, n, g } -> DgHochschildCupProduct( P, 3, m, f, n, g );;
br := { m, f, n, g } -> DgGerstenhaberBracket( P, 3, m, f, n, g );;
D := { i, u } -> PreCompose( u, K^i );;
e := IdentityMorphism( v );; xx := PreCompose( x, x );;
f := co( 1, [ x ], x ) + co( 1, [], x );;
g := co( 0, [ xx ], x ) + co( 0, [ x ], e );;
D( 1, cup( 1, f, 0, g ) ) = cup( 2, D( 1, f ), 0, g ) - cup( 1, f, 1, D( 0, g ) );
#! true
D( 0, br( 1, f, 0, g ) ) = br( 2, D( 1, f ), 0, g ) + br( 1, f, 1, D( 0, g ) );
#! true
br( 0, g, 0, g ) = 2*DgHochschildInsertion( P, 3, 0, g, 0, g );
#! true
h := co( 2, [], xx );;
j := br( 0, g, 1, br( 0, g, 2, h ) );;
not IsZeroForMorphisms( j ) and 2*j = br( -1, br( 0, g, 0, g ), 2, h );
#! true
D( -1, br( 0, g, 0, g ) ) = br( 1, D( 0, g ), 0, g ) - br( 0, g, 1, D( 0, g ) );
#! true
cup( 1, f, 2, cup( 0, g, 2, h ) ) = cup( 1, cup( 1, f, 0, g ), 2, h );
#! true
DgHochschildClassOrFail( P, 3, 0, g ) = fail;
#! true
#! @EndExample
