# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Cycles and homotopy classes
#! @Section The degree-zero models

#! @Description
#! Retain the terms, differentials and finite bounds of the DG object.
#! @Arguments X
#! @Returns a cochain complex
DeclareAttribute( "AsCochainComplex", IsDgCochainComplex );

#! @Description
#! Regard a bounded cochain complex as a DG object over the same base.
#! @Arguments X
#! @Returns a DG cochain complex
DeclareAttribute( "AsDgCochainComplex", IsCochainComplex );

#! @Description
#! Convert a closed degree-zero map to a cochain map, keeping every component.
#! @Arguments f
#! @Returns a cochain morphism
DeclareAttribute( "AsCochainComplexMorphism", IsDgCochainComplexMorphism );

#! @Description
#! Regard a cochain map between bounded complexes as a closed degree-zero map.
#! @Arguments f
#! @Returns a DG morphism
DeclareAttribute( "AsDgCochainComplexMorphism", IsCochainMorphism );

#! @Description
#! The projection from the ordinary cochain model of degree-zero cycles
#! to its quotient by null-homotopic maps.
#! @Arguments dg
#! @Returns a CAP functor
DeclareAttribute( "ProjectionOntoDgHomotopyCategory", IsDgCochainComplexCategory );

#! @Section Shifted representatives

#! @Description
#! Send a closed degree-$n$ map to its class from $X$ to $Y[n]$.
#! @Arguments f
#! @Returns a morphism in the homotopy category
DeclareAttribute( "HomotopyClassOfDgMorphism", IsDgCochainComplexMorphism );

#! @Description
#! Read the stored representative of a class from $X$ to $Y[n]$,
#! undo the target shift and retain the components in degree $n$.
#! The representative depends on the chosen cochain map.
#! @Arguments phi, n
#! @Returns a closed DG morphism
DeclareOperation( "DgRepresentativeOfHomotopyClass", [ IsHomotopyCategoryByCochainsMorphism, IsInt ] );

#! @Description
#! For a closed degree-$n$ boundary use a cochain null-homotopy of the
#! shifted map to construct a primitive of degree $n-1$.
#! @Arguments f
#! @Returns a DG morphism
DeclareAttribute( "DgWitnessFromNullHomotopy", IsDgCochainComplexMorphism );

#! @Section The comparison on Hom objects

#! @Description
#! Compare the degree-$n$ cohomology of the DG Hom complex with the
#! Hom object from $X$ to $Y[n]$ in the homotopy category.
#! Requires a common abelian Hom range. Apply <C>InverseForMorphisms</C>
#! for the reverse comparison.
#! @Arguments X, Y, n
#! @Returns an isomorphism in the Hom range
DeclareOperation( "DgHomCohomologyIsomorphism", [ IsDgCochainComplex, IsDgCochainComplex, IsInt ] );

#! @Description
#! Factor a closed map through the cycles and project modulo boundaries.
#! The source of the resulting morphism is the distinguished object.
#! @Arguments f
#! @Returns a generalized element of the cohomology object
DeclareAttribute( "DgHomCohomologyClass", IsDgCochainComplexMorphism );

#! @Description
#! Lift a generalized element of the cohomology object to a closed
#! degree-$n$ map. The distinguished object must be projective.
#! @Arguments X, Y, n, eta
#! @Returns a DG morphism
DeclareOperation( "DgRepresentativeOfCohomologyClass",
    [ IsDgCochainComplex, IsDgCochainComplex, IsInt, IsCapCategoryMorphism ] );
