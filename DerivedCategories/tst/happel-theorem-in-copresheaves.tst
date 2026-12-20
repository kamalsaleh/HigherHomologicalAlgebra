gap> START_TEST("happel-theorem-in-copresheaves.tst");

gap> LoadPackage( "FunctorCategories", false );
true
gap> LoadPackage( "DerivedCategories", false );
true
gap> q := FinQuiver( "q(v1,v2,v3,v4)[a:v1->v2,b:v2->v4,c:v1->v3,d:v3->v4]" );;
gap> k := HomalgFieldOfRationals( );;
gap> F_q := PathCategory( q );;
gap> kF_q := k[F_q];;
gap> rho := [ PreCompose( kF_q.a, kF_q.b ) - PreCompose( kF_q.c, kF_q.d ) ];;
gap> B :=  kF_q / rho;;
gap> IsAdmissibleAlgebroid( B );;
gap> B := AlgebroidFromDataTables( B );;
gap> Assert( 0, IsAdmissibleAlgebroid( B ) );;
gap> AB := AdditiveClosure( B );;
gap> coPSh_B := CoPreSheaves( B : overhead := false );;
gap> D_coPSh_B := DerivedCategoryByCochains( coPSh_B : overhead := false );;
gap> I := ExtendFunctorToAdditiveClosureOfSource( CoYonedaEmbedding( B ) );;
gap> P1 := I( [ B.("v1") ] / AB );;
gap> P2 := I( [ B.("v2") ] / AB );;
gap> P3 := I( [ B.("v3") ] / AB );;
gap> P4 := I( [ B.("v4") ] / AB );;
gap> f := AdditiveClosureMorphism( [ B.("v2"), B.("v3") ] / AB, [ [ B.("b") ], [ B.("d") ] ], [ B.("v4") ] / AB );;
gap> U := KernelObject( I( f ) );;
gap> seq := CreateStrongExceptionalSequence( [ P1, U, P2, P3 ] );;
gap> seq_oid := AbstractionAlgebroid( seq );;
gap> Assert( 0, Dimension( seq_oid ) = 9 );
gap> # The sequence gives an adjunction between two different categories.
gap> # Derive its tensor functor on projectives and its Hom functor on injectives.
gap> H := RightDerivedFunctorByCochains( HomFunctorOfStrongExceptionalSequence( seq ) );;
gap> T := LeftDerivedFunctorByCochains( TensorProductFunctorOfStrongExceptionalSequence( seq ) );;
gap> epsilon := CounitOfDerivedTensorHomAdjunction( seq );;
gap> eta := UnitOfDerivedTensorHomAdjunction( seq );;
gap> stalk := StalkFunctor( D_coPSh_B, 0 );;
gap> X4 := stalk( P4 );;
gap> e := epsilon( X4 );;
gap> Assert( 0, IsWellDefined( e ) and IsIsomorphism( e ) );
gap> Assert( 0, IsEqualForObjects( Source( e ), T( H( X4 ) ) ) );
gap> # U has a two-term injective resolution.
gap> e_U := epsilon( stalk( U ) );;
gap> Assert( 0, IsWellDefined( e_U ) and IsIsomorphism( e_U ) );
gap> K_PSh := UnderlyingCategory( RangeOfFunctor( H ) );;
gap> PSh := DefiningCategory( K_PSh );;
gap> F := IndecomposableProjectiveObjects( PSh )[1];;
gap> stalk_F := StalkFunctor( RangeOfFunctor( H ), 0 )( F );;
gap> u := eta( stalk_F );;
gap> Assert( 0, IsWellDefined( u ) and IsIsomorphism( u ) );
gap> Assert( 0, IsWellDefined( UnitOfTensorHomAdjunction( seq )( ZeroObject( PSh ) ) ) );
gap> # Compare the two composites in the homotopy categories of projectives.
gap> V := UniversalFunctorFromDerivedCategory( LocalizationFunctorByProjectiveObjects( UnderlyingCategory( D_coPSh_B ) ) );;
gap> triangle := PreCompose( V( T( u ) ), V( epsilon( T( stalk_F ) ) ) );;
gap> Assert( 0, IsCongruentForMorphisms( triangle, IdentityMorphism( V( T( stalk_F ) ) ) ) );
gap> D := EquivalenceFromFullSubcategoryOfProjectivesObjectsIntoAdditiveClosureOfSource( PSh );;
gap> D := ExtendFunctorToHomotopyCategoriesByCochains( D );;
gap> L := UniversalFunctorFromDerivedCategory( LocalizationFunctorByProjectiveObjects( K_PSh ) );;
gap> triangle := PreCompose( L( eta( H( X4 ) ) ), L( H( e ) ) );;
gap> Assert( 0, IsCongruentForMorphisms( triangle, IdentityMorphism( L( H( X4 ) ) ) ) );
gap> Q := D( L( H( X4 ) ) );;
gap> Assert( 0, IsWellDefined( Q ) );
gap> Assert( 0, RankOfObject( HomStructure( Q, Q ) ) = 1 );
gap> # Resolve U and cancel the contractible terms left by derived Hom.
gap> Q_U := D( L( H( stalk( U ) ) ) );;
gap> K_E := CapCategory( Q_U );;
gap> E2 := StalkFunctor( K_E, 0 )( [ seq_oid.E2 ] / DefiningCategory( K_E ) );;
gap> Assert( 0, IsEqualForObjects( SimplifyObject( Q_U, infinity ), E2 ) );
gap> proj_U := SimplifyObject_IsoFromInputObject( Q_U, infinity );;
gap> incl_U := SimplifyObject_IsoToInputObject( Q_U, infinity );;
gap> Assert( 0, IsOne( PreCompose( proj_U, incl_U ) ) and IsOne( PreCompose( incl_U, proj_U ) ) );
gap> W := stalk( DirectSum( [ P1, U, P2, P3 ] ) );;
gap> Assert( 0, RankOfObject( HomStructure( W, W ) ) = 9 );
gap> Assert( 0, IsZeroForObjects( HomStructure( Shift( W, 1 ), W ) ) and IsZeroForObjects( HomStructure( Shift( W, -1 ), W ) ) );
gap> basis := BasisOfExternalHom( W, W );;
gap> Assert( 0, ForAll( basis, IsWellDefined ) );
gap> Assert( 0, IsCongruentForMorphisms( basis[1] + basis[2] - basis[1], basis[2] ) );
gap> Assert( 0, HomStructure( PreCompose( [ basis[1], basis[2], basis[3] ] ) ) = PreCompose( HomStructure( basis[2] ), HomStructure( basis[1], basis[3] ) ) );
gap> Assert( 0, CoefficientsOfMorphism( Sum( basis ) ) = [ 1, 1, 1, 1, 1, 1, 1, 1, 1 ] );
gap> # @drop_example_in_Julia

#
gap> STOP_TEST("happel-theorem-in-copresheaves.tst", 1);
