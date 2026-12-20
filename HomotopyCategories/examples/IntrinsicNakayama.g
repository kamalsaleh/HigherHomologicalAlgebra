# SPDX-License-Identifier: GPL-2.0-or-later
#! @Chapter Examples
#! @Section Nakayama from composition in an algebroid
#! Work in bounded complexes over the additive closure. For the path
#! algebroid we use the two-term resolution indexed by vertices and
#! arrows. Both functors are defined on chain maps.
#! @Example
LoadPackage( "HomotopyCategories", false );;
k := HomalgFieldOfRationals( );;
B := k[PathCategory( FinQuiver( "q(u,v,w)[a:u->v,b:v->w]" ) )];;
A := AlgebroidFromDataTables( B );;
K := HomotopyCategoryByCochains( AdditiveClosure( A ) );;
S := StalkFunctor( K, 0 );;
a := S( AsAdditiveClosureMorphism( A.a ) );;
b := S( AsAdditiveClosureMorphism( A.b ) );;
nu := MatrixNakayamaFunctorOrFail( A );;
inv := InverseMatrixNakayamaFunctorOrFail( A );;
ForAll( [ nu, inv ], F -> IsWellDefined( F( a ) ) and not IsZero( F( a ) ) and
    IsCongruentForMorphisms( F( PreCompose( a, b ) ), PreCompose( F( a ), F( b ) ) ) );
#! true
x := CreateComplex( K, [ AsAdditiveClosureMorphism( A.a ) ], -1 );;
r := PerfectYonedaAuslanderReitenComponent( A, x, 2 );;
IsEmpty( r.unresolved ) and Length( r.vertices ) = 8 and Length( r.arrows ) = 8;
#! true
Length( r.meshes ) = 6 and ForAll( r.meshes, m -> IsZero( Sum( List( m.terms, PreCompose ) ) ) );
#! true
#! @EndExample
#! With the length-two path killed, use the normalized bar resolution.
#! Check that both composites recover the input up to homotopy.
#! @Example
A := AlgebroidFromDataTables( B / [ PreCompose( B.a, B.b ) ] );;
K := HomotopyCategoryByCochains( AdditiveClosure( A ) );;
x := CreateComplex( K, [ AsAdditiveClosureMorphism( A.a ) ], -1 );;
nu := MatrixNakayamaFunctorOrFail( A );;
inv := InverseMatrixNakayamaFunctorOrFail( A );;
ForAll( [ nu, inv ], F -> IsWellDefined( F( x ) ) and
    IsCongruentForMorphisms( F( IdentityMorphism( x ) ), IdentityMorphism( F( x ) ) ) );
#! true
ForAll( [ [ nu, inv ], [ inv, nu ] ], pair -> ForAny( BasisOfExternalHom( x,
    SimplifyObject( pair[2]( SimplifyObject( pair[1]( x ), 1 ) ), 1 ) ), IsIsomorphism ) );
#! true
#! @EndExample
#! For the dual numbers a symmetric nonsingular pairing identifies
#! the dual bimodule with the regular bimodule.
#! @Example
B := k[PathCategory( FinQuiver( "dual(o)[x:o->o]" ) )];;
A := AlgebroidFromDataTables( B / [ B.x^2 ] );;
K := HomotopyCategoryByCochains( AdditiveClosure( A ) );;
x := StalkFunctor( K, 0 )( Source( AsAdditiveClosureMorphism( A.x ) ) );;
f := BasisOfJacobsonRadicalOfEndomorphismAlgebra( x )[1];;
d := MatrixAlmostVanishingMorphismOrFail( A, x );;
not IsZero( d ) and IsZero( PreCompose( f, d ) );
#! true
#! @EndExample
