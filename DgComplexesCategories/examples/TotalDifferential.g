# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section The signed Leibniz rule on mixed maps
#! A contracting homotopy h satisfies D(h) = id. Both terms
#! in the Leibniz rule for its square are nonzero and cancel.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
V := CategoryOfRows( HomalgFieldOfRationals( ) );;
dg := DgCochainComplexCategory( V );;
u := IdentityMorphism( CategoryOfRowsObject( V, 1 ) );;
disk := DgCochainComplex( dg, [ u ], 0 );;
T := TotalDgCategory( dg );;
x := ObjectConstructor( T, disk );;
e := IdentityMorphism( x );;
h := TotalDgMorphism( x, [ DgCochainComplexMorphism( disk, disk, -1, [ u ], 1 ) ], x );;
Differential( h ) = e and GradingInvolution( h ) = -h;
#! true
f := e + h;;
NonZeroDegreesOfMorphism( f );
#! [ -1, 0 ]
GradingInvolution( GradingInvolution( f ) ) = f;
#! true
Differential( GradingInvolution( f ) ) = -GradingInvolution( Differential( f ) );
#! true
IsZeroForMorphisms( Differential( Differential( f ) ) );
#! true
Differential( PreCompose( f, f ) ) = PreCompose( Differential( f ), f ) + PreCompose( GradingInvolution( f ), Differential( f ) );
#! true
IsZeroForMorphisms( PreCompose( h, h ) ) and not IsZeroForMorphisms( h );
#! true
y := ObjectConstructor( T, DgCochainComplex( dg, [ u ], 2 ) );;
p := TotalDgMorphism( x, [ DgCochainComplexMorphism( disk, ObjectDatum( y ), 2, [ u, u ], 0 ) ], y );;
PreCompose( PreCompose( h, f ), p ) = PreCompose( h, PreCompose( f, p ) );
#! true
IsWellDefinedForMorphisms( p ) and PreCompose( f, p ) = p + PreCompose( h, p );
#! true
#! @EndExample
