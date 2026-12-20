# SPDX-License-Identifier: GPL-2.0-or-later
# ComplexesCategories: Category of (co)chain complexes of an additive category
#
# Implementations
#
##
BindGlobal( "COMPLEXES_STALK_FUNCTOR", function( C, A, i )
    local F;
    F := CapFunctor( "Stalk functor", A, C );
    AddObjectFunction( F, X -> CreateComplex( C, X, i ) );
    AddMorphismFunction( F, { S, f, T } -> CreateComplexMorphism( C, S, [ f ], i, T ) );
    return F;
end );

InstallMethodWithCache( StalkFunctor, [ IsComplexesCategory, IsInt ],
    { C, i } -> COMPLEXES_STALK_FUNCTOR( C, UnderlyingCategory( C ), i ) );

InstallMethod( InclusionFunctorIntoComplexesCategoryByCochains, [ IsCapCategory ],
    A -> StalkFunctor( ComplexesCategoryByCochains( A ), 0 ) );

InstallMethod( InclusionFunctorIntoComplexesCategoryByChains, [ IsCapCategory ],
    A -> StalkFunctor( ComplexesCategoryByChains( A ), 0 ) );

BindGlobal( "COMPLEXES_HOMOLOGY_FUNCTOR", function( C, A, i, obj, mor )
    local F;
    F := CapFunctor( Concatenation( NameFunction( obj ), " in degree ", String( i ) ), C, A );
    AddObjectFunction( F, X -> obj( X, i ) );
    AddMorphismFunction( F, { S, f, T } -> mor( f, i ) );
    return F;
end );

BindGlobal( "_complexes_ExtendFunctorToComplexesCategories",
  
  function( S, F, T )
    local name, ch_F;
    
    if ForAll( [ S, T ], IsComplexesCategoryByCochains ) then
        name := "co";
    else
        name := "";
    fi;
    
    ch_F := CapFunctor( Concatenation( "Extension of ( ", Name( F ), " ) to ", name, "chain complexes" ), S, T );
    
    AddObjectFunction( ch_F, C ->
          CreateComplex(
                T,
                ApplyMap( Objects( C ), o -> ApplyFunctor( F, o ) ),
                ApplyMap( Differentials( C ), delta -> ApplyFunctor( F, delta ) ),
                LowerBound( C ),
                UpperBound( C ) ) );
    
    AddMorphismFunction( ch_F,
      { source, phi, range } ->
          CreateComplexMorphism(
                T,
                source,
                ApplyMap( Morphisms( phi ), m -> ApplyFunctor( F, m ) ),
                range ) );
    
    return ch_F;
    
end );

##
InstallMethod( ExtendFunctorToComplexesCategoriesByChains,
          [ IsCapFunctor ],
  F -> _complexes_ExtendFunctorToComplexesCategories(
              ComplexesCategoryByChains( SourceOfFunctor( F ) ),
              F,
              ComplexesCategoryByChains( RangeOfFunctor( F ) ) ) );

##
InstallMethod( ExtendFunctorToComplexesCategoriesByCochains,
          [ IsCapFunctor ],
  F -> _complexes_ExtendFunctorToComplexesCategories(
              ComplexesCategoryByCochains( SourceOfFunctor( F ) ),
              F,
              ComplexesCategoryByCochains( RangeOfFunctor( F ) ) ) );
 

InstallMethodWithCache( HomologyFunctor, [ IsComplexesCategoryByChains, IsInt ],
    { C, i } -> COMPLEXES_HOMOLOGY_FUNCTOR( C, UnderlyingCategory( C ), i, HomologyAt, HomologyFunctorialAt ) );

InstallMethodWithCache( CohomologyFunctor, [ IsComplexesCategoryByCochains, IsInt ],
    { C, i } -> COMPLEXES_HOMOLOGY_FUNCTOR( C, UnderlyingCategory( C ), i, CohomologyAt, CohomologyFunctorialAt ) );

BindGlobal( "COMPLEXES_DEGREE_REVERSAL", function( K )
    local F;
    F := CapFunctor( "Degree reversal", K, ModelingCategory( K ) );
    AddObjectFunction( F, X -> ModelingObject( K, X ) );
    AddMorphismFunction( F, { S, f, T } -> ModelingMorphism( K, f ) );
    return F;
end );

InstallMethod( EquivalenceToCochainCategory, [ IsComplexesCategoryByChains ], COMPLEXES_DEGREE_REVERSAL );
