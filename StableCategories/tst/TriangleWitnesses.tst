# SPDX-License-Identifier: GPL-2.0-or-later
#@local k, B, A, C, V, M, S, X, Y, f, g, h
#@local check, rotate, octahedron, eq, j, q, t, z, mixed, triangle, a, b
#@local c, data, original, i, p, m

gap> LoadPackage( "StableCategories", false );;

gap> k := HomalgFieldOfRationals( );;
gap> B := k[PathCategory( FinQuiver( "tri(v)[x:v->v]" ) )];;
gap> A := AlgebroidFromDataTables( B / [ B.x^3 ] );;
gap> C := PreSheaves( A : check_admissibility := true, FinalizeCategory := false );;
gap> AddExactStructureFromAbelianCategory( C );
gap> AddFrobeniusStructure( C, MonomorphismIntoInjectiveEnvelopeObject, EpimorphismFromProjectiveCoverObject );
gap> Finalize( C );;
gap> V := 1 / Target( C );;
gap> M := CreatePreSheafByValues( C, Pair( [ V ], [ ZeroMorphism( V, V ) ] ) );;

gap> S := StableCategoryOfFrobeniusCategory( C );;
gap> X := M / S;;
gap> Y := InverseShiftOfObject( X );;
gap> f := BasisOfExternalHom( Y, X )[1];;
gap> g := BasisOfExternalHom( X, Y )[1];;
gap> eq := IsCongruentForMorphisms;;
gap> j := MorphismIntoStandardConeObject;;
gap> q := MorphismFromStandardConeObject;;

# Compare (a,b,c) to the standard triangle of a, in both directions.
gap> check := function ( a, b, c, into, from )
>     Assert( 0, IsWellDefined( into ) and IsWellDefined( from ) );
>     Assert( 0, eq( PreCompose( into, from ), IdentityMorphism( Target( b ) ) ) );
>     Assert( 0, eq( PreCompose( from, into ), IdentityMorphism( StandardConeObject( a ) ) ) );
>     Assert( 0, eq( PreCompose( b, into ), j( a ) ) );
>     Assert( 0, eq( PreCompose( into, q( a ) ), c ) );
>     Assert( 0, eq( PreCompose( j( a ), from ), b ) );
>     Assert( 0, eq( PreCompose( from, c ), q( a ) ) );
> end;;

# The identity triangle with a nonzero third object admits a
# comparison with the standard cone, but that map is not invertible.
# With all three arrows zero the comparison system has no solution.
gap> for a in [ IdentityMorphism( X ), ZeroMorphism( X, X ) ] do
>     b := ZeroMorphism( X, X );
>     c := ZeroMorphism( X, ShiftOfObject( X ) );
>     Assert( 0, not IsExactTriangle( a, b, c ) );
>     Assert( 0, WitnessIsomorphismIntoStandardConeObject( a, b, c ) = fail );
>     Assert( 0, WitnessIsomorphismFromStandardConeObject( a, b, c ) = fail );
>     t := ExactTriangle( CategoryOfExactTriangles( S ), a, b, c );
>     Assert( 0, not IsWellDefined( t ) );
>     Assert( 0, ConflationFromExactTriangle( t ) = fail );
>     Assert( 0, WitnessIsomorphismIntoStandardExactTriangle( t ) = fail );
>     Assert( 0, WitnessIsomorphismFromStandardExactTriangle( t ) = fail );
> od;

# Transport the standard triangle by minus the identity on the cone.
gap> a := ZeroMorphism( X, X );;
gap> b := -j( a );;
gap> c := -q( a );;
gap> IsExactTriangle( a, b, c );
true
gap> check( a, b, c, WitnessIsomorphismIntoStandardConeObject( a, b, c ),
>     WitnessIsomorphismFromStandardConeObject( a, b, c ) );;

# The chosen injective conflation has connecting map -id, not +id.
gap> i := InflationIntoSomeExactInjectiveObject( M );;
gap> p := ExactCokernelProjection( i );;
gap> t := ExactTriangleFromConflation( S, i, p );;
gap> eq( t^2, -IdentityMorphism( ShiftOfObject( X ) ) );
true
gap> eq( t^2, ConnectingMorphismOfConflation( S, i, p ) );
true
gap> IsExactTriangle( t^0, t^1, t^2 );
true
gap> m := MorphismOfExactTrianglesFromMorphismOfConflations( t, -IdentityMorphism( M ),
>     -IdentityMorphism( Target( i ) ), -IdentityMorphism( Target( p ) ), t );;
gap> IsWellDefined( m );
true

gap> for original in [ t, StandardExactTriangle( f ), ExactTriangle( CategoryOfExactTriangles( S ), a, b, c ) ] do
>     data := ConflationFromExactTriangle( original );
>     Assert( 0, IsConflationPair( data.inflation, data.deflation ) );
>     Assert( 0, IsWellDefined( data.toOriginal ) and IsWellDefined( data.fromOriginal ) );
>     Assert( 0, eq( PreCompose( data.toOriginal, data.fromOriginal ), IdentityMorphism( data.triangle ) ) );
>     Assert( 0, eq( PreCompose( data.fromOriginal, data.toOriginal ), IdentityMorphism( original ) ) );
>     check( data.triangle^0, data.triangle^1, data.triangle^2,
>         WitnessIsomorphismIntoStandardExactTriangle( data.triangle )[2],
>         WitnessIsomorphismFromStandardExactTriangle( data.triangle )[2] );
> od;

# For the nonsplit extension of the simple by itself over Q[x]/(x^3),
# all three stable arrows are nonzero. Compare with the unsigned map
# induced on cokernels by the extension into the injective envelope.
gap> i := UnderlyingCell( g );;
gap> p := ExactCokernelProjection( i );;
gap> t := ExactTriangleFromConflation( S, i, p );;
gap> a := InflationIntoSomeExactInjectiveObject( Source( i ) );;
gap> b := ExactInjectiveColift( i, a );;
gap> c := ColiftAlongDeflation( p, PreCompose( b, ExactCokernelProjection( a ) ) ) / S;;
gap> not IsZeroForMorphisms( t^0 ) and not IsZeroForMorphisms( t^1 );
true
gap> eq( t^2, -c ) and not eq( t^2, c );
true
gap> check( t^0, t^1, t^2, WitnessIsomorphismIntoStandardExactTriangle( t )[2],
>     WitnessIsomorphismFromStandardExactTriangle( t )[2] );;

# The split extension has zero connecting class.
gap> i := InjectionOfCofactorOfDirectSum( [ M, M ], 1 );;
gap> p := ProjectionInFactorOfDirectSum( [ M, M ], 2 );;
gap> IsZeroForMorphisms( ConnectingMorphismOfConflation( S, i, p ) );
true

gap> rotate := function ( a )
>     check( j( a ), q( a ), -ShiftOfMorphism( a ),
>         WitnessIsomorphismIntoStandardConeObjectByRotationAxiom( a ),
>         WitnessIsomorphismFromStandardConeObjectByRotationAxiom( a ) );
>     check( DomainMorphismByInverseRotationAxiom( a ), a, MorphismFromConeObjectByInverseRotationAxiom( a ),
>         WitnessIsomorphismIntoStandardConeObjectByInverseRotationAxiom( a ),
>         WitnessIsomorphismFromStandardConeObjectByInverseRotationAxiom( a ) );
> end;;

gap> octahedron := function ( a, b, c )
>     local u, v, w;
>     u := DomainMorphismByOctahedralAxiom( a, b, c );
>     v := MorphismIntoConeObjectByOctahedralAxiom( a, b, c );
>     w := MorphismFromConeObjectByOctahedralAxiom( a, b, c );
>     Assert( 0, eq( PreCompose( j( a ), u ), PreCompose( b, j( c ) ) ) );
>     Assert( 0, eq( PreCompose( u, q( c ) ), q( a ) ) );
>     Assert( 0, eq( PreCompose( j( c ), v ), j( b ) ) );
>     Assert( 0, eq( PreCompose( v, q( b ) ), PreCompose( q( c ), ShiftOfMorphism( a ) ) ) );
>     Assert( 0, eq( w, PreCompose( q( b ), ShiftOfMorphism( j( a ) ) ) ) );
>     check( u, v, w,
>         WitnessIsomorphismIntoStandardConeObjectByOctahedralAxiom( a, b, c ),
>         WitnessIsomorphismFromStandardConeObjectByOctahedralAxiom( a, b, c ) );
> end;;

gap> not eq( ShiftOfMorphism( f ), -ShiftOfMorphism( f ) );
true
gap> rotate( f );
gap> rotate( g );
gap> rotate( IdentityMorphism( X ) );
gap> h := PreCompose( f, g );;
gap> not IsZeroForMorphisms( UnderlyingCell( h ) );
true
gap> IsZeroForMorphisms( h );
true
gap> octahedron( f, g, h );
gap> octahedron( f, g, ZeroMorphism( Y, Y ) );

# Nonzero connecting map and a non-strict shift adjunction.
gap> z := ZeroMorphism( X, X );;
gap> octahedron( z, z, z );
gap> not IsZeroForMorphisms( MorphismFromConeObjectByOctahedralAxiom( z, z, z ) );
true
gap> mixed := DirectSum( [ M, Source( EpimorphismFromProjectiveCoverObject( M ) ) ] ) / S;;
gap> rotate( ZeroMorphism( mixed, Y ) );

# Exercise the public triangle constructors including their cached witnesses.
gap> for t in [ Rotation( StandardExactTriangle( f ) : compute_witnesses := true ),
>            InverseRotation( StandardExactTriangle( g ) : compute_witnesses := true ),
>            ExactTriangleByOctahedralAxiom( f, g, ZeroMorphism( Y, Y ) : compute_witnesses := true ) ] do
>     Assert( 0, HasWitnessIsomorphismIntoStandardExactTriangle( t ) );
>     Assert( 0, HasWitnessIsomorphismFromStandardExactTriangle( t ) );
>     Assert( 0, IsWellDefined( WitnessIsomorphismIntoStandardExactTriangle( t ) ) );
>     Assert( 0, IsWellDefined( WitnessIsomorphismFromStandardExactTriangle( t ) ) );
> od;

# Transport along witnesses when the input triangle is not standard.
gap> t := Rotation( StandardExactTriangle( f ) : compute_witnesses := true );;
gap> for triangle in [ Rotation( t : compute_witnesses := true ),
>                InverseRotation( t : compute_witnesses := true ),
>                ExactTriangleByOctahedralAxiom( t, StandardExactTriangle( t ^ 1 ),
>                    StandardExactTriangle( PreCompose( t ^ 0, t ^ 1 ) ) : compute_witnesses := true ) ] do
>     Assert( 0, IsWellDefined( WitnessIsomorphismIntoStandardExactTriangle( triangle ) ) );
>     Assert( 0, IsWellDefined( WitnessIsomorphismFromStandardExactTriangle( triangle ) ) );
> od;
