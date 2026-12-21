# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter DG functor categories
#! @Section Total functors and transformations
#! @Description
#! Extend a DG functor by images to finite sums. Use ApplyFunctor on
#! the resulting CAP functor. PreCompose preserves the induced Hom maps.
#! @Arguments F
DeclareAttribute( "TotalDgFunctor", IsCapFunctor );
DeclareAttribute( "UnderlyingHomogeneousDgFunctor", IsCapFunctor );

DeclareOperation( "DgFunctorOnHom", [ IsCapFunctor, IsTotalDgObject, IsTotalDgObject ] );
DeclareOperation( "DgFunctorOnCohomology", [ IsCapFunctor, IsTotalDgObject, IsTotalDgObject, IsInt ] );

#! @Description
#! Check a family of total maps in source vertex order. Return fail
#! if an endpoint or a signed naturality equation fails.
#! @Arguments F, G, components
DeclareOperation( "TotalDgNaturalTransformationOrFail", [ IsCapFunctor, IsCapFunctor, IsList ] );

#! @Description
#! Evaluate a possibly inhomogeneous transformation at a total source object.
#! @Arguments eta, X
DeclareOperation( "DgComponentAt", [ IsTotalDgNaturalTransformation, IsTotalDgObject ] );

#! @Description
#! Convert a closed degree-zero family, including zero, to a CAP natural transformation.
#! @Arguments eta
DeclareAttribute( "AsCapNaturalTransformation", IsTotalDgNaturalTransformation );

#! @Description
#! Form the total category of DG functors by images from a presented
#! source to a generated target. Both arguments are total categories.
#! @Arguments S, T
DeclareOperation( "DgFunctorCategory", [ IsTotalDgCategory, IsTotalDgCategory ] );

#! @Description
#! Vertical composition is ordinary composition in the total functor category.
#! @Arguments eta, theta
DeclareOperation( "VerticalPreCompose", [ IsTotalDgNaturalTransformation, IsTotalDgNaturalTransformation ] );

#! @Description
#! Whisker eta by the source of theta, then theta by the range of eta.
#! This order fixes the sign convention for odd components.
#! @Arguments eta, theta
DeclareOperation( "HorizontalPreCompose", [ IsTotalDgNaturalTransformation, IsTotalDgNaturalTransformation ] );

#! @Description
#! Return the named vertex or arrow in the total category of a presentation.
#! @Arguments T, name
DeclareOperation( "DgGenerator", [ IsTotalDgCategory, IsString ] );

#! @Description
#! Check a proposed assignment of total objects and maps in presentation order.
#! Nonzero arrow images must have the prescribed degree. A zero image
#! is interpreted in the degree of its source generator.
#! @Arguments S, T, objects, arrows
DeclareOperation( "DgFunctorByImagesOrFail", [ IsTotalDgCategory, IsTotalDgCategory, IsList, IsList ] );

#! @Description
#! Return the strict CAP functor induced by the assignment.
#! @Arguments S, T, objects, arrows
DeclareOperation( "DgFunctorByImages", [ IsTotalDgCategory, IsTotalDgCategory, IsList, IsList ] );
