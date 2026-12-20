# SPDX-License-Identifier: GPL-2.0-or-later
gap> START_TEST( "Hochschild" );
gap> LoadPackage( "FunctorCategories", false );;
gap> LoadPackage( "DerivedCategories", false );;
gap> k := HomalgFieldOfRationals( );;
gap> B := k[PathCategory( FinQuiver( "q(u,v)[a:u->v,b:u->v]" ) )];;
gap> K := AlgebroidFromDataTables( B );;
gap> A := TensorProductOfAlgebroids( K, K );;
gap> C := HochschildCochainComplexOrFail( A );;
gap> IsWellDefined( C );
true
gap> HH := i -> HochschildCohomologyOrFail( A, i );;
gap> List( [ 0 .. 3 ], i -> RankOfObject( HH( i ) ) );
[ 1, 6, 9, 0 ]
gap> cup := HochschildCupProductOrFail( A, 1, 1 );;
gap> IsEpimorphism( cup ) and RankOfObject( ImageObject( cup ) ) = 9;
true
gap> IsZero( cup + PreCompose( Braiding( HH( 1 ), HH( 1 ) ), cup ) );
true
gap> IsOne( HochschildCupProductOrFail( A, 0, 1 ) ) and IsOne( HochschildCupProductOrFail( A, 1, 0 ) );
true
gap> IsZero( HochschildCupProductOrFail( A, 1, 2 ) );
true
gap> B := k[PathCategory( FinQuiver( "q(u)[x:u->u]" ) )];;
gap> D := AlgebroidFromDataTables( B / [ B.x * B.x ] );;
gap> HochschildCochainComplexOrFail( D ) = fail and HochschildCupProductOrFail( D, 1, 1 ) = fail;
true
gap> STOP_TEST( "Hochschild", 1 );
