# SPDX-License-Identifier: GPL-2.0-or-later
#! @Chapter Examples
#! @Section Change of arrow basis and restriction to one vertex
#! @Example
LoadPackage( "FunctorCategories", false );;
LoadPackage( "DerivedCategories", false );;
k := HomalgFieldOfRationals( );;
Q := k[PathCategory( FinQuiver( "q(u,v)[a:u->v,b:u->v]" ) )];;
K := AlgebroidFromDataTables( Q );;
vertices := SetOfObjects( K );;
arrows := SetOfGeneratingMorphisms( K );;
shear := c -> CreateFunctor( K, vertices, [ arrows[1] + c*arrows[2], arrows[2] ], K );;
forward := HochschildRestrictionOrFail( shear( 1 ) );;
backward := HochschildRestrictionOrFail( shear( -1 ) );;
IsOne( PreCompose( forward, backward ) ) and IsOne( PreCompose( backward, forward ) );
#! true
IsIsomorphism( CohomologyFunctorialAt( forward, 1 ) ) and not IsOne( CohomologyFunctorialAt( forward, 1 ) );
#! true
#! @EndExample
#! Full faithfulness alone does not imply a Hochschild isomorphism.
#! @Example
tablesHH := DataTablesOfLinearCategory( K, [ vertices[1] ] );;
pointHH := AlgebroidFromDataTables( tablesHH{[ 1 .. 7 ]} :
    range_of_HomStructure := RangeCategoryOfHomomorphismStructure( K ) );;
incHH := CapFunctor( "First vertex", pointHH, K );;
AddObjectFunction( incHH, tablesHH[8].embedding_on_objects );;
AddMorphismFunction( incHH, tablesHH[8].embedding_on_morphisms );;
restrictionHH := HochschildRestrictionOrFail( incHH );;
IsWellDefined( restrictionHH ) and not IsQuasiIsomorphism( restrictionHH );
#! true
HochschildComparisonOrFail( incHH, shear( 1 ) ) = fail;
#! true
#! @EndExample
