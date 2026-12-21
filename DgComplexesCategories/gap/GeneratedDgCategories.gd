# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Generated DG subcategories
#! @Section Constructors and membership

DeclareCategory( "IsGeneratedDgSubcategory", IsCapSubcategory );
DeclareCategory( "IsGeneratedDgObject", IsObjectInASubcategory );
DeclareCategory( "IsGeneratedDgMorphism", IsMorphismInASubcategory and IsDgComplexMorphism );

#! @Description
#! Generate the identity, differential, composition and linear closure
#! of the given maps on the listed bounded complexes. Requires finite
#! vector-space Hom complexes with computable lifts.
#! @Arguments objects, arrows
#! @Returns a CAP subcategory
DeclareOperation( "GeneratedDgSubcategory", [ IsDenseList, IsDenseList ] );

#! @Description
#! Test an ambient homogeneous map for membership in the generated span.
#! @Arguments S, f
#! @Returns a boolean
DeclareOperation( "IsInGeneratedDgSubcategory", [ IsGeneratedDgSubcategory, IsDgCochainComplexMorphism ] );

#! @Description
#! Return the cochain embedding of the generated Hom complex into the ambient one.
#! @Arguments X, Y
#! @Returns a cochain morphism
DeclareOperationWithCache( "EmbeddingOfGeneratedDgHom", [ IsGeneratedDgObject, IsGeneratedDgObject ] );

DeclareOperation( "BasisOfHomogeneousDgMorphisms", [ IsGeneratedDgObject, IsGeneratedDgObject, IsInt ] );
DeclareAttribute( "AmbientBasisOfGeneratedDgSubcategory", IsGeneratedDgSubcategory );
DeclareAttribute( "GeneratingDgMorphisms", IsGeneratedDgSubcategory );
DeclareAttribute( "NamesOfDgGenerators", IsGeneratedDgSubcategory );

#! @Description
#! Look up an object or arrow by its local name in a presentation.
#! @Arguments S, name
#! @Returns a subcategory cell
DeclareOperation( "DgGenerator", [ IsGeneratedDgSubcategory, IsString ] );

#! @Description
#! Construct the generated DG category of a bounded component presentation
#! over the rationals. Accepts the three lists separately or as a triple.
#! @Arguments objects, arrows, relations
#! @Returns a generated DG subcategory
DeclareGlobalFunction( "DgCochainComplexCategoryFromGeneratorsAndRelations" );
