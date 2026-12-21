# SPDX-License-Identifier: GPL-2.0-or-later
# DgComplexesCategories: Category of graded (co)chain complexes of an additive category
#
# Declarations
#

#! @Chapter Homogeneous morphisms

#! @Section Morphism filters

#! @Description
#! Tests the common morphism filter for DG complexes.
#! @Arguments f
#! @Returns a boolean
DeclareCategory( "IsDgComplexMorphism", IsCapCategoryMorphism );
#! @Description
#! Tests whether <A>f</A> is a homogeneous map of DG cochain complexes.
#! @Arguments f
#! @Returns a boolean
DeclareCategory( "IsDgCochainComplexMorphism", IsDgComplexMorphism );

#! @Section Constructing a homogeneous map

#! @Description
#! Takes a Z-function with components $X^i\to Y^{i+n}$.
#! Uses the smaller lower and larger upper object bounds of the two
#! complexes as conservative bounds on the source indices.
#! @Arguments X, Y, n, components
#! @Returns a homogeneous morphism
DeclareOperation( "DgCochainComplexMorphism", [ IsDgCochainComplex, IsDgCochainComplex, IsInt, IsZFunction ] );
#! @Description
#! Records the inclusive source indices $[l,u]$ for a Z-function
#! of degree-$n$ components. Supply zero components outside that interval.
#! <C>MorphismDatum( f )</C> is the tuple of degree, components, lower
#! bound and upper bound. Reconstruct the map with
#! <C>MorphismConstructor( dg, X, MorphismDatum( f ), Y )</C>.
#! @Arguments X, Y, n, components, l, u
#! @Returns a homogeneous morphism
DeclareOperation( "DgCochainComplexMorphism", [ IsDgCochainComplex, IsDgCochainComplex, IsInt, IsZFunction, IsInt, IsInt ] );

#! @Description
#! Extends a dense list of components by zero. The first component
#! maps $X^l$ to $Y^{l+n}$. A list of length $r$ ends at source degree
#! $l+r-1$. The empty list gives the zero map of the specified degree.
#! @Arguments X, Y, n, L, l
#! @Returns a homogeneous morphism
DeclareOperation( "DgCochainComplexMorphism", [ IsDgCochainComplex, IsDgCochainComplex, IsInt, IsDenseList, IsInt ] );

#! @Section Degree and differential

#! @Description
#! Returns the shift $n$ in the target index, which may be negative.
#! @Arguments f
#! @Returns an integer
DeclareAttribute( "DegreeOfDgComplexMorphism", IsDgComplexMorphism );

CapJitAddTypeSignature( "DegreeOfDgComplexMorphism", [ IsDgComplexMorphism ], IsInt );

#! @Description
#! Returns the degree-$(n+1)$ map with components
#! $D(f)^i=d_X^i f^{i+1}-(-1)^n f^i d_Y^{i+n}$.
#! If $f$ is supported on $[l,u]$, the differential may already
#! be nonzero at $l-1$.
#! @Arguments f
#! @Returns a homogeneous morphism
DeclareAttribute( "Differential", IsDgComplexMorphism );

#! @Section Cycles, boundaries and witnesses

#! @Description
#! Tests whether all components of $D(f)$ vanish.
#! @Arguments f
#! @Returns a boolean
DeclareProperty( "IsClosedDgComplexMorphism", IsDgComplexMorphism );
#! @Description
#! Tests whether the degree is zero and the map is closed.
#! @Arguments f
#! @Returns a boolean
DeclareProperty( "IsClosedDgComplexMorphismInDegreeZero", IsDgComplexMorphism );

#! @Description
#! Tests whether the component representing $f$ in the Hom complex
#! vanishes after projection to the cokernel of $D^{n-1}$. This detects
#! boundaries when the Hom range is abelian and the distinguished object
#! is projective. It requires the corresponding cokernel operation.
#! @Arguments f
#! @Returns a boolean
DeclareProperty( "IsExactDgComplexMorphism", IsDgComplexMorphism );
#! @Description
#! Tests whether the degree is zero and the map is exact, i.e. null-homotopic.
#! @Arguments f
#! @Returns a boolean
DeclareProperty( "IsExactDgComplexMorphismInDegreeZero", IsDgComplexMorphism );

#! @Description
#! For an exact degree-$n$ map returns a degree-$(n-1)$ map $h$ with
#! $D(h)=f$. Test exactness first. The method requires a Hom range
#! known to be abelian with enough projectives and a projective
#! distinguished object. It factors the representative through the
#! image of $D^{n-1}$ and lifts along the epimorphism onto that image.
#! For $n=0$, the result is a homotopy from $f$ to zero.
#! @Arguments f
#! @Returns a homogeneous morphism
DeclareAttribute( "WitnessForExactnessOfDgComplexMorphism", IsDgComplexMorphism );

#! @Section Components and display

#! @Description
#! Returns the family of components indexed by source degree.
#! @Arguments f
#! @Returns a Z-function
DeclareAttribute( "Morphisms", IsDgComplexMorphism );
#! @Description
#! Returns the component $f^i:X^i\to Y^{i+n}$.
#! @Arguments f, i
#! @Returns a CAP morphism
KeyDependentOperation( "MorphismAt", IsDgComplexMorphism, IsInt, ReturnTrue );

#! @Description
#! <C>f[i]</C> abbreviates <C>MorphismAt( f, i )</C>.
#! @Arguments f, i
#! @Returns a CAP morphism
DeclareOperation( "\[\]", [ IsDgComplexMorphism, IsInt ] );

CapJitAddTypeSignature( "\[\]", [ IsDgComplexMorphism, IsInt ], function ( input_types )
    
    return CapJitDataTypeOfMorphismOfCategory( UnderlyingCategory( input_types[1].category ) );
    
end );

#! @Description
#! Returns the upper bound on source indices, which need not be minimal.
#! @Arguments f
#! @Returns an integer
DeclareAttribute( "UpperBoundOfDgComplexMorphism", IsDgComplexMorphism );

CapJitAddTypeSignature( "UpperBoundOfDgComplexMorphism", [ IsDgComplexMorphism ], IsInt );

#! @Description
#! Returns the lower bound on source indices, which need not be maximal.
#! @Arguments f
#! @Returns an integer
DeclareAttribute( "LowerBoundOfDgComplexMorphism", IsDgComplexMorphism );

CapJitAddTypeSignature( "LowerBoundOfDgComplexMorphism", [ IsDgComplexMorphism ], IsInt );

#! @Description
#! Displays components from source degree $u$ down to $l$ and prints the degree of the map.
#! @Arguments f, l, u
#! @Returns nothing
DeclareOperation( "Display", [ IsDgComplexMorphism, IsInt, IsInt ] );
