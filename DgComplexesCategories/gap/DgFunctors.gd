# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter DG functors
#! @Section Operations

DeclareAttribute( "DgFunctorHomMaps", IsCapFunctor );

#! @Description
#! Construct a strict DG functor between generated categories over the
#! same ground field. The source must have a finite presentation model.
#! Give object images and homogeneous arrow images in presentation order.
#! Return fail for an incompatible assignment.
#! @Arguments S, T, objects, arrows
#! @Returns a CAP functor or fail
DeclareOperation( "DgFunctorByImagesOrFail",
    [ IsGeneratedDgSubcategory, IsGeneratedDgSubcategory, IsList, IsList ] );

#! @Description
#! Construct the functor or raise an error for an incompatible assignment.
#! @Arguments S, T, objects, arrows
#! @Returns a CAP functor
DeclareOperation( "DgFunctorByImages",
    [ IsGeneratedDgSubcategory, IsGeneratedDgSubcategory, IsList, IsList ] );

#! @Description
#! Return the degree-zero cochain map on Hom complexes for a functor
#! constructed by images.
#! @Arguments F, X, Y
#! @Returns a cochain morphism
DeclareOperation( "DgFunctorOnHom", [ IsCapFunctor, IsGeneratedDgObject, IsGeneratedDgObject ] );

#! @Description
#! Return the induced linear map on degree n Hom cohomology.
#! @Arguments F, X, Y, n
#! @Returns a morphism in the ground category
DeclareOperation( "DgFunctorOnCohomology",
    [ IsCapFunctor, IsGeneratedDgObject, IsGeneratedDgObject, IsInt ] );
