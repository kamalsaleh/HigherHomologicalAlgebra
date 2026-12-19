# SPDX-License-Identifier: GPL-2.0-or-later
gap> START_TEST( "StableAlmostSplitMorphisms" );
gap> LoadPackage( "StableCategories", false );;
gap> LoadPackage( "FunctorCategories", false );;

# The two simples of the radical-square-zero two-cycle are exchanged
# by translation. The projective middle terms vanish in the quotient.
gap> k := HomalgFieldOfRationals( );;
gap> B := k[PathCategory( FinQuiver( "cycle(u,v)[a:u->v,b:v->u]" ) )];;
gap> A := AlgebroidFromDataTables( B / [ PreCompose( B.a, B.b ), PreCompose( B.b, B.a ) ] );;
gap> C := PreSheaves( A : check_admissibility := true, FinalizeCategory := false );;
gap> AddExactStructureFromAbelianCategory( C );;
gap> AddFrobeniusStructure( C, MonomorphismIntoInjectiveEnvelopeObject, EpimorphismFromProjectiveCoverObject );;
gap> Finalize( C );;
gap> S := StableCategoryOfFrobeniusCategory( C );;
gap> Y := YonedaEmbedding( A );;
gap> U := CokernelObject( ApplyFunctor( Y, A.b ) ) / S;;
gap> V := CokernelObject( ApplyFunctor( Y, A.a ) ) / S;;
gap> iso := { x, y } -> ForAny( BasisOfExternalHom( x, y ), IsIsomorphism );;
gap> iso( AuslanderReitenTranslateOrFail( U ), V ) and not iso( U, V );
true
gap> iso( RightSerreObject( U ), U );
true
gap> IsZeroForObjects( Source( MinimalRightAlmostSplitMorphism( U ) ) );
true
gap> IsZeroForObjects( Range( MinimalLeftAlmostSplitMorphism( V ) ) );
true
gap> tr := AuslanderReitenTriangleEndingInOrFail( U );;
gap> IsExactTriangle( tr[1], tr[2], tr[3] ) and IsIsomorphism( tr[3] );
true
gap> STOP_TEST( "StableAlmostSplitMorphisms", 1 );
