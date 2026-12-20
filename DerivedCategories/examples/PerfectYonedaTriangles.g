# SPDX-License-Identifier: GPL-2.0-or-later
#! @Chapter Examples
#! @Section Auslander-Reiten triangles in the additive model
#! Lift the middle simple of the rational path algebroid of type A3.
#! Only the almost vanishing map of each triangle is transported.
#! Complete it in the homotopy category and cancel contractible summands.
#! @Example
LoadPackage( "FunctorCategories", false );;
LoadPackage( "DerivedCategories", false );;
k := HomalgFieldOfRationals( );;
B := k[PathCategory( FinQuiver( "q(u,v,w)[a:u->v,b:v->w]" ) )];;
A := AlgebroidFromDataTables( B );;
C := PreSheaves( A : check_admissibility := true );;
D := DerivedCategoryByCochains( C );;
s := StalkFunctor( D, 0 )( SimpleObjects( C )[2] );;
x := InversePerfectYonedaEquivalence( C )( PerfectObjectOrFail( s, 1 ) );;
r := PerfectYonedaAuslanderReitenComponent( C, x, 1 );;
IsEmpty( r.unresolved ) and r.depths = [ 0, 1, 1 ] and Length( r.meshes ) = 2;
#! true
ending := r.meshes[1].triangle;;
starting := r.meshes[2].triangle;;
IsEqualForObjects( Source( ending[3] ), x ) and not IsZero( ending[3] );
#! true
IsEqualForObjects( Range( starting[1] ), x ) and not IsZero( starting[1] );
#! true
ForAll( [ ending, starting ], t -> ForAll( t, IsWellDefined ) and CallFuncList( IsExactTriangle, t ) );
#! true
ForAll( r.meshes, m -> IsZero( Sum( List( m.terms, PreCompose ) ) ) );
#! true
ForAll( r.arrows, e -> e.valuation = [ 1, 1 ] and ForAll( e.maps, f -> not IsZero( f ) ) );
#! true
#! @EndExample
#! For the dual numbers global dimension is infinite. The projective
#! stalk still admits both triangles. A decomposable seed is rejected.
#! @Example
B := k[PathCategory( FinQuiver( "dual(o)[x:o->o]" ) )];;
A := AlgebroidFromDataTables( B / [ B.x^2 ] );;
C := PreSheaves( A : check_admissibility := true );;
K := SourceOfFunctor( PerfectYonedaEquivalence( C ) );;
p := StalkFunctor( K, 0 )( Source( AsAdditiveClosureMorphism( A.x ) ) );;
CallFuncList( IsExactTriangle, PerfectYonedaTriangleEndingInOrFail( C, p ) );
#! true
CallFuncList( IsExactTriangle, PerfectYonedaTriangleStartingInOrFail( C, p ) );
#! true
PerfectYonedaTriangleEndingInOrFail( C, DirectSum( [ p, p ] ) ) = fail;
#! true
#! @EndExample
