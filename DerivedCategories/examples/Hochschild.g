# SPDX-License-Identifier: GPL-2.0-or-later
#! @Chapter Examples
#! @Section Hochschild cohomology and cup products
#! The Kronecker algebra has three independent outer derivations.
#! In its tensor square the two factors contribute three classes each
#! in degree one. Their mixed products span degree two.
#! @Example
LoadPackage( "FunctorCategories", false );;
LoadPackage( "DerivedCategories", false );;
k := HomalgFieldOfRationals( );;
B := k[PathCategory( FinQuiver( "q(u,v)[a:u->v,b:u->v]" ) )];;
K := AlgebroidFromDataTables( B );;
A := TensorProductOfAlgebroids( K, K );;
C := HochschildCochainComplexOrFail( A );;
IsWellDefined( C );
#! true
HH := i -> HochschildCohomologyOrFail( A, i );;
List( [ 0 .. 3 ], i -> RankOfObject( HH( i ) ) );
#! [ 1, 6, 9, 0 ]
cup := HochschildCupProductOrFail( A, 1, 1 );;
IsEpimorphism( cup ) and RankOfObject( ImageObject( cup ) ) = 9;
#! true
IsZero( cup + PreCompose( Braiding( HH( 1 ), HH( 1 ) ), cup ) );
#! true
IsOne( HochschildCupProductOrFail( A, 0, 1 ) ) and IsOne( HochschildCupProductOrFail( A, 1, 0 ) );
#! true
IsZero( HochschildCupProductOrFail( A, 1, 2 ) );
#! true
B := k[PathCategory( FinQuiver( "q(u)[x:u->u]" ) )];;
D := AlgebroidFromDataTables( B / [ B.x * B.x ] );;
HochschildCochainComplexOrFail( D ) = fail and HochschildCupProductOrFail( D, 1, 1 ) = fail;
#! true
#! @EndExample
