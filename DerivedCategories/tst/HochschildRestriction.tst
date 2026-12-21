# SPDX-License-Identifier: GPL-2.0-or-later
gap> START_TEST( "HochschildRestriction" );
gap> LoadPackage( "FunctorCategories", false );;
gap> LoadPackage( "DerivedCategories", false );;
gap> k := HomalgFieldOfRationals( );;
gap> Q := k[PathCategory( FinQuiver( "q(u,v)[a:u->v,b:u->v]" ) )];;
gap> K := AlgebroidFromDataTables( Q );;
gap> vertices := SetOfObjects( K );;
gap> arrows := SetOfGeneratingMorphisms( K );;
gap> shear := c -> CreateFunctor( K, vertices, [ arrows[1] + c*arrows[2], arrows[2] ], K );;
gap> forward := HochschildRestrictionOrFail( shear( 1 ) );;
gap> backward := HochschildRestrictionOrFail( shear( -1 ) );;
gap> IsOne( PreCompose( forward, backward ) ) and IsOne( PreCompose( backward, forward ) );
true
gap> IsIsomorphism( CohomologyFunctorialAt( forward, 1 ) ) and not IsOne( CohomologyFunctorialAt( forward, 1 ) );
true
gap> tablesHH := DataTablesOfLinearCategory( K, [ vertices[1] ] );;
gap> pointHH := AlgebroidFromDataTables( tablesHH{[ 1 .. 7 ]} :
>     range_of_HomStructure := RangeCategoryOfHomomorphismStructure( K ) );;
gap> incHH := CapFunctor( "First vertex", pointHH, K );;
gap> AddObjectFunction( incHH, tablesHH[8].embedding_on_objects );;
gap> AddMorphismFunction( incHH, tablesHH[8].embedding_on_morphisms );;
gap> restrictionHH := HochschildRestrictionOrFail( incHH );;
gap> IsWellDefined( restrictionHH ) and not IsQuasiIsomorphism( restrictionHH );
true
gap> HochschildComparisonOrFail( incHH, shear( 1 ) ) = fail;
true
gap> STOP_TEST( "HochschildRestriction", 1 );
