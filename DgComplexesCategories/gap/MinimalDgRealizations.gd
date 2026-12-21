# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Minimal faithful realizations
#! @Section Operations

#! @Description
#! Return the matrix of degree sets of the presented Hom spaces in vertex order.
#! @Arguments S
#! @Returns a list of lists of integer sets
DeclareAttribute( "DgPresentationSupport", IsGeneratedDgSubcategory );

#! @Description
#! Return the inclusive term bounds of the current component model in vertex order.
#! @Arguments S
#! @Returns a list of intervals
DeclareAttribute( "DgRealizationBounds", IsGeneratedDgSubcategory );

#! @Description
#! Take the interval hull of the incoming graded support at each vertex.
#! @Arguments S
#! @Returns a list of intervals
DeclareAttribute( "SufficientBoundsForDgRealization", IsGeneratedDgSubcategory );

#! @Description
#! Rebuild the same presentation with the given inclusive intervals
#! and full arrow overlaps. The result can lose morphisms.
#! @Arguments S, bounds
#! @Returns a generated DG subcategory
DeclareOperation( "DgRealizationWithBounds", [ IsGeneratedDgSubcategory, IsList ] );

#! @Description
#! Minimize the sum of interval lengths over all faithful component models.
#! The source must have a finite computable path model.
#! @Arguments S
#! @Returns a generated DG subcategory
DeclareAttribute( "MinimalFaithfulDgRealization", IsGeneratedDgSubcategory );

#! @Description
#! Return fail for a faithful model. Otherwise return a record with a nonzero
#! homogeneous morphism and the evaluation functor sending it to zero.
#! @Arguments S
#! @Returns a record or fail
DeclareAttribute( "ObstructionToFaithfulDgRealization", IsGeneratedDgSubcategory );

#! @Description
#! Find a minimum directly from vertex names, arrow triples and relations
#! without first constructing the regular component model.
#! @Arguments names, arrows, relations
#! @Returns a generated DG subcategory
DeclareOperation( "MinimalFaithfulDgRealizationFromGeneratorsAndRelations", [ IsList, IsList, IsList ] );
