# SPDX-License-Identifier: GPL-2.0-or-later
# DgComplexesCategories: Category of graded (co)chain complexes of an additive category
#
# Declarations
#

#! @Chapter DG cochain complexes

#! @Section Objects and their data

#! @Description
#! Tests the common object filter for DG complexes.
#! @Arguments X
#! @Returns a boolean
DeclareCategory( "IsDgComplex", IsCapCategoryObject );
#! @Description
#! Tests whether <A>X</A> is a DG cochain complex.
#! @Arguments X
#! @Returns a boolean
DeclareCategory( "IsDgCochainComplex", IsDgComplex );

#! @Section Constructing a complex

#! @Description
#! Uses a Z-function of differentials without specifying bounds.
#! The term at $i$ is the source of <C>diffs[i]</C>. Use this form for
#! component access. Operations that enumerate the support, including
#! the Hom complex construction, require both bounds.
#! @Arguments dg, diffs
#! @Returns a DG cochain complex
DeclareOperation( "DgCochainComplex", [ IsDgCochainComplexCategory, IsZFunction ] );
#! @Description
#! Uses a Z-function of differentials and inclusive object bounds
#! $[l,u]$. Supply zero terms outside these bounds. The constructor
#! records the bounds without truncating the Z-function.
#! <C>ObjectDatum( X )</C> pairs the differentials with the pair of
#! bounds, or with <C>fail</C> for unspecified support.
#! <C>ObjectConstructor( dg, ObjectDatum( X ) )</C> reconstructs the complex.
#! @Arguments dg, diffs, l, u
#! @Returns a DG cochain complex
DeclareOperation( "DgCochainComplex", [ IsDgCochainComplexCategory, IsZFunction, IsInt, IsInt ] );
#! @Description
#! Takes a nonempty dense list of consecutive differentials starting at
#! degree $l$ and extends it by zero. A list of length $r$ specifies
#! $r+1$ terms in degrees $l,\ldots,l+r$. Consecutive arrows must
#! compose to zero. Use <C>IsWellDefinedForObjects</C> to check this.
#! For a stalk in degree $l$, supply the single arrow from its term to zero.
#! @Arguments dg, L, l
#! @Returns a DG cochain complex
DeclareOperation( "DgCochainComplex", [ IsDgCochainComplexCategory, IsDenseList, IsInt ] );

#! @Section Terms and differentials

#! @Description
#! Returns the family of differentials indexed by their source degrees.
#! @Arguments X
#! @Returns a Z-function
DeclareAttribute( "Differentials", IsDgComplex );
#! @Description
#! Returns $d_X^i:X^i\to X^{i+1}$.
#! @Arguments X, i
#! @Returns a CAP morphism
KeyDependentOperation( "DifferentialAt", IsDgComplex, IsInt, ReturnTrue );

#! @Description
#! <C>X^i</C> abbreviates <C>DifferentialAt( X, i )</C>.
#! @Arguments X, i
#! @Returns a CAP morphism
DeclareOperation( "\^", [ IsDgComplex, IsInt ] );

CapJitAddTypeSignature( "\^", [ IsDgComplex, IsInt ], function ( input_types )
    
    return CapJitDataTypeOfMorphismOfCategory( UnderlyingCategory( input_types[1].category ) );
    
end );

#! @Description
#! Returns the family of terms of the complex.
#! @Arguments X
#! @Returns a Z-function
DeclareAttribute( "Objects", IsDgComplex );
#! @Description
#! Returns the term in degree $i$.
#! @Arguments X, i
#! @Returns a CAP object
KeyDependentOperation( "ObjectAt", IsDgComplex, IsInt, ReturnTrue );

#! @Description
#! <C>X[i]</C> abbreviates <C>ObjectAt( X, i )</C>.
#! @Arguments X, i
#! @Returns a CAP object
DeclareOperation( "\[\]", [ IsDgComplex, IsInt ] );

CapJitAddTypeSignature( "\[\]", [ IsDgComplex, IsInt ], function ( input_types )
    
    return CapJitDataTypeOfObjectOfCategory( UnderlyingCategory( input_types[1].category ) );
    
end );

#! @Section Bounds and display

#! @Description
#! Returns the inclusive lower object bound. The first term may be zero.
#! @Arguments X
#! @Returns an integer
DeclareAttribute( "LowerBoundOfDgComplex", IsDgComplex );

CapJitAddTypeSignature( "LowerBoundOfDgComplex", [ IsDgComplex ], IsInt );

#! @Description
#! Returns the inclusive upper object bound. The last term may be zero.
#! @Arguments X
#! @Returns an integer
DeclareAttribute( "UpperBoundOfDgComplex", IsDgComplex );

CapJitAddTypeSignature( "UpperBoundOfDgComplex", [ IsDgComplex ], IsInt );

#! @Description
#! Displays terms from degree $u$ down to $l$ and the intervening differentials.
#! @Arguments X, l, u
#! @Returns nothing
DeclareOperation( "Display", [ IsDgComplex, IsInt, IsInt ] );

CapJitAddTypeSignature( "Minimum", [ IsInt, IsInt ], IsInt );
CapJitAddTypeSignature( "Maximum", [ IsInt, IsInt ], IsInt );
