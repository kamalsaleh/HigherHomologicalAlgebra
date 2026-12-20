# SPDX-License-Identifier: GPL-2.0-or-later
gap> START_TEST( "DerivedTriangles" );
gap> LoadPackage( "DerivedCategories", false );;
gap> LoadPackage( "Bicomplexes", false );;
gap> LoadPackage( "FreydCategoriesForCAP", false );;
gap> rows := CategoryOfRows( HomalgRingOfIntegers() );;
gap> A := FreydCategory( rows );;
gap> M := FreydCategoryObject( 3 * IdentityMorphism( CategoryOfRowsObject( 1, rows ) ) );;
gap> D := DerivedCategoryByCochains( A );;
gap> obj := StalkFunctor( D, 0 )( M );;
gap> K := UnderlyingCategory( D );;
gap> q := QuasiIsomorphismFromProjectiveResolution( UnderlyingCell( obj ), true );;
gap> L := LocalizationFunctor( K );;
gap> T := ExtendFunctorToCategoryOfTriangles( L )( StandardExactTriangle( q ) );;
gap> IsZero( T^2 ) and IsIsomorphism( T^0 );
true
gap> f := MorphismConstructor( obj, [ q, ZeroMorphism( Source( q ), Range( q ) ) ], obj );;
gap> z := ZeroMorphism( obj, obj );;
gap> IsWellDefined( f ) and IsCongruentForMorphisms( f, z );
true
gap> e := IdentityMorphism( obj );;
gap> m := MorphismBetweenStandardConeObjects( f, e, e, z );;
gap> IsWellDefined( m ) and IsIsomorphism( m );
true
gap> j := MorphismIntoStandardConeObject;;
gap> p := MorphismFromStandardConeObject;;
gap> IsCongruentForMorphisms( PreCompose( j( f ), m ), j( z ) );
true
gap> IsCongruentForMorphisms( PreCompose( m, p( z ) ), p( f ) );
true
gap> LoadPackage( "LinearAlgebraForCAP", false );;
gap> A := MatrixCategory( HomalgFieldOfRationals() );;
gap> D := DerivedCategoryByCochains( A );;
gap> S := StalkFunctor( D, 0 );;
gap> B := StalkFunctor( UnderlyingCategory( D ), 0 );;
gap> summands := [ 1 / A, 1 / A ];;
gap> a := DirectSum( summands );;
gap> b := PreCompose( ProjectionInFactorOfDirectSum( summands, 1 ), InjectionOfCofactorOfDirectSum( summands, 1 ) );;
gap> e := IdentityMorphism( a );;
gap> f := MorphismConstructor( S( a ), [ B( 2 * e ), B( 2 * b ) ], S( a ) );;
gap> g := MorphismConstructor( S( a ), [ B( 3 * e ), B( 3 * ( e - b ) ) ], S( a ) );;
gap> h := PreCompose( f, g );;
gap> eq := IsCongruentForMorphisms;;
gap> eq( f, S( b ) ) and eq( g, S( e - b ) ) and IsWellDefined( h ) and IsZero( h );
true
gap> eq( InverseShiftOfMorphism( ShiftOfMorphism( f ) ), f );
true
gap> IsEqualForObjects( Shift( S( a ), -2 ), ShiftOfObjectByInteger( S( a ), -2 ) );
true
gap> G := ExtendExactFunctorToDerivedCategoriesByCochains( IdentityFunctor( A ) );;
gap> U := ExtendFunctorToCategoryOfTriangles( G )( StandardExactTriangle( f ) );;
gap> IsExactTriangle( U^0, U^1, U^2 );
true
gap> IsExactTriangle( f, j( f ), p( f ) );
true
gap> r := WitnessIsomorphismIntoStandardConeObjectByRotationAxiom( f );;
gap> IsIsomorphism( r ) and eq( PreCompose( p( f ), r ), j( j( f ) ) )
>     and eq( PreCompose( r, p( j( f ) ) ), -ShiftOfMorphism( f ) );
true
gap> t := DomainMorphismByInverseRotationAxiom( f );;
gap> r := WitnessIsomorphismIntoStandardConeObjectByInverseRotationAxiom( f );;
gap> IsIsomorphism( r ) and eq( PreCompose( f, r ), j( t ) ) and eq( PreCompose( r, p( t ) ), j( f ) );
true
gap> u := DomainMorphismByOctahedralAxiom( f, g, h );;
gap> v := MorphismIntoConeObjectByOctahedralAxiom( f, g, h );;
gap> w := MorphismFromConeObjectByOctahedralAxiom( f, g, h );;
gap> l := WitnessIsomorphismIntoStandardConeObjectByOctahedralAxiom( f, g, h );;
gap> ForAll( [ u, v, w, l ], IsWellDefined ) and IsIsomorphism( l );
true
gap> eq( PreCompose( j( f ), u ), PreCompose( g, j( h ) ) ) and eq( PreCompose( u, p( h ) ), p( f ) );
true
gap> eq( PreCompose( j( h ), v ), j( g ) ) and eq( PreCompose( v, p( g ) ), PreCompose( p( h ), ShiftOfMorphism( f ) ) );
true
gap> eq( PreCompose( v, l ), j( u ) ) and eq( PreCompose( l, p( u ) ), w );
true
gap> eq( PreCompose( p( g ), ShiftOfMorphism( j( f ) ) ), w );
true
gap> ForAll( [ WitnessIsomorphismFromStandardConeObjectByRotationAxiom( f ),
>     WitnessIsomorphismFromStandardConeObjectByInverseRotationAxiom( f ),
>     WitnessIsomorphismFromStandardConeObjectByOctahedralAxiom( f, g, h ) ], IsIsomorphism );
true
gap> STOP_TEST( "DerivedTriangles", 1 );
