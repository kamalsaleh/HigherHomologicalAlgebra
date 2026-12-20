# SPDX-License-Identifier: GPL-2.0-or-later
# HomotopyCategories: Homotopy categories of additive categories
#
# Declarations
#
#
#####################################################################

DeclareCategory( "IsHomotopyCategoryObject", IsQuotientCategoryObject );

DeclareCategory( "IsHomotopyCategoryByCochainsObject", IsHomotopyCategoryObject );
DeclareCategory( "IsHomotopyCategoryByChainsObject", IsHomotopyCategoryObject );

#= comment for Julia
DeclareOperation( "\[\]",
            [ IsHomotopyCategoryObject, IsInt ] );

DeclareOperation( "\^",
            [ IsHomotopyCategoryObject, IsInt ] );
# =#

DeclareAttribute( "AsChainComplex", IsHomotopyCategoryObject );
DeclareAttribute( "AsCochainComplex", IsHomotopyCategoryObject );


KeyDependentOperation( "ApplyShift", IsHomotopyCategoryObject, IsInt, ReturnTrue );
KeyDependentOperation( "ApplyUnsignedShift", IsHomotopyCategoryObject, IsInt, ReturnTrue );


#! @Section Minimal representatives
#! @Description
#! Return the minimal representative of a bounded complex, or fail
#! if termwise cancellation is unavailable. SimplifyObject keeps the
#! input in that case. Its two comparison maps are inverse up to homotopy.
#! @Arguments X
DeclareAttribute( "MinimalComplexOrFail", IsHomotopyCategoryObject );
#! @Description
#! Return the minimal representative. Requires a successful splitting.
#! @Arguments X
DeclareAttribute( "MinimalComplex", IsHomotopyCategoryObject );
