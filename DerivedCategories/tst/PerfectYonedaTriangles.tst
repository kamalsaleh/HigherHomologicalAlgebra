# SPDX-License-Identifier: GPL-2.0-or-later
gap> START_TEST( "PerfectYonedaTriangles" );
gap> LoadPackage( "FunctorCategories", false );;
gap> LoadPackage( "DerivedCategories", false );;
gap> k := HomalgFieldOfRationals( );;
gap> B := k[PathCategory( FinQuiver( "q(u,v,w)[a:u->v,b:v->w]" ) )];;
gap> A := AlgebroidFromDataTables( B );;
gap> C := PreSheaves( A : check_admissibility := true );;
gap> D := DerivedCategoryByCochains( C );;
gap> s := StalkFunctor( D, 0 )( SimpleObjects( C )[2] );;
gap> x := InversePerfectYonedaEquivalence( C )( PerfectObjectOrFail( s, 1 ) );;
gap> r := PerfectYonedaAuslanderReitenComponent( C, x, 1 );;
gap> IsEmpty( r.unresolved ) and r.depths = [ 0, 1, 1 ] and Length( r.meshes ) = 2;
true
gap> ending := r.meshes[1].triangle;;
gap> starting := r.meshes[2].triangle;;
gap> IsEqualForObjects( Source( ending[3] ), x ) and not IsZero( ending[3] );
true
gap> IsEqualForObjects( Range( starting[1] ), x ) and not IsZero( starting[1] );
true
gap> ForAll( [ ending, starting ], t -> ForAll( t, IsWellDefined ) and CallFuncList( IsExactTriangle, t ) );
true
gap> ForAll( r.meshes, m -> IsZero( Sum( List( m.terms, PreCompose ) ) ) );
true
gap> ForAll( r.arrows, e -> e.valuation = [ 1, 1 ] and ForAll( e.maps, f -> not IsZero( f ) ) );
true
gap> B := k[PathCategory( FinQuiver( "dual(o)[x:o->o]" ) )];;
gap> A := AlgebroidFromDataTables( B / [ B.x^2 ] );;
gap> C := PreSheaves( A : check_admissibility := true );;
gap> K := SourceOfFunctor( PerfectYonedaEquivalence( C ) );;
gap> p := StalkFunctor( K, 0 )( Source( AsAdditiveClosureMorphism( A.x ) ) );;
gap> CallFuncList( IsExactTriangle, PerfectYonedaTriangleEndingInOrFail( C, p ) );
true
gap> CallFuncList( IsExactTriangle, PerfectYonedaTriangleStartingInOrFail( C, p ) );
true
gap> PerfectYonedaTriangleEndingInOrFail( C, DirectSum( [ p, p ] ) ) = fail;
true
gap> STOP_TEST( "PerfectYonedaTriangles", 1 );
