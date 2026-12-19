# SPDX-License-Identifier: GPL-2.0-or-later
gap> START_TEST( "StableARTriangles" );
gap> LoadPackage( "StableCategories", false );;
gap> LoadPackage( "FunctorCategories", false );;
gap> k := HomalgFieldOfRationals( );;
gap> B := k[PathCategory( FinQuiver( "dual(o)[x:o->o]" ) )];;
gap> A := AlgebroidFromDataTables( B / [ B.x^3 ] );;
gap> C := PreSheaves( A : check_admissibility := true );;
gap> Y := YonedaEmbedding( A );; z := ApplyFunctor( Y, A.x );;
gap> M := CokernelObject( C, z );; N := CokernelObject( C, PreCompose( z, z ) );;
gap> P := Source( z );;
gap> S := StableCategoryOfFrobeniusCategory( C, MonomorphismIntoInjectiveEnvelopeObject, EpimorphismFromProjectiveCoverObject );;
gap> XX := M / S;; YY := N / S;;
gap> tr := AuslanderReitenTriangleEndingInOrFail( XX );;
gap> [ IsExactTriangle( tr[1], tr[2], tr[3] ), IsZeroForMorphisms( tr[3] ), Range( tr[2] ) = XX ];
[ true, false, true ]
gap> left := AuslanderReitenTriangleStartingInOrFail( XX );;
gap> [ Range( left[1] ) = XX, IsZeroForMorphisms( left[1] ), Source( left[1] ) = InverseShiftOfObject( Range( left[3] ) ) ];
[ true, false, true ]
gap> delta := -PreCompose( UnitOfShiftAdjunction( Range( left[3] ) ), ShiftOfMorphism( left[1] ) );;
gap> IsExactTriangle( left[2], left[3], delta );
true
gap> mixed := DirectSum( C, [ P, M ] ) / S;;
gap> tr := AuslanderReitenTriangleEndingInOrFail( mixed );;
gap> Range( tr[2] ) = mixed and IsExactTriangle( tr[1], tr[2], tr[3] );
true
gap> [ AuslanderReitenTriangleEndingInOrFail( P / S ), AuslanderReitenTriangleStartingInOrFail( DirectSum( [ XX, YY ] ) ) ];
[ fail, fail ]
gap> dual := AuslanderReitenTriangleEndingInOrFail( Opposite( XX ) );;
gap> dual = List( Reversed( left ), Opposite );
true
gap> STOP_TEST( "StableARTriangles", 1 );
