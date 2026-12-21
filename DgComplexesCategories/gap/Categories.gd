# SPDX-License-Identifier: GPL-2.0-or-later
# DgComplexesCategories: Category of graded (co)chain complexes of an additive category
#
# Declarations
#

#! @Chapter Categories and constructors

#! @Section The ambient category

#! @Description
#! Tests the common category filter used for DG complexes.
#! @Arguments C
#! @Returns a boolean
DeclareCategory( "IsDgChainOrCochainComplexCategory", IsCapCategory );

#! @Description
#! Tests whether <A>C</A> is a DG cochain complex category.
#! @Arguments C
#! @Returns a boolean
DeclareCategory( "IsDgCochainComplexCategory", IsDgChainOrCochainComplexCategory );

#! @Description
#! Constructs the DG category of cochain complexes over an additive
#! category <A>A</A>. Recover the base with <C>UnderlyingCategory</C>.
#! If the base has a Hom range, the DG Hom range consists of complexes
#! over that range. For a self-enriched base the DG category is its own range.
#! Use <C>DgCochainComplexCategory( A : FinalizeCategory := false )</C>
#! to install additional operations before calling <C>Finalize</C>.
#! The options <C>FinalizeCategory</C> and <C>overhead</C> default to true.
#! @Arguments A
#! @Returns a CAP category
DeclareAttribute( "DgCochainComplexCategory", IsCapCategory );

CapJitAddTypeSignature( "UnderlyingCategory", [ IsDgChainOrCochainComplexCategory ], function ( input_types )
    
    return CapJitDataTypeOfCategory( UnderlyingCategory( input_types[1].category ) );
    
end );

DeclareGlobalFunction( "ADD_BASIC_FUNCTIONS_TO_DG_COCHAIN_COMPLEX_CATEGORY" );
