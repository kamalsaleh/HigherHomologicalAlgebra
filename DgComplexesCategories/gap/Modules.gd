# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Right DG modules
#! @Section Modules and maps

DeclareCategory( "IsRightDgModuleCategory", IsCapCategory );
DeclareCategory( "IsRightDgModule", IsCapCategoryObject );
DeclareCategory( "IsRightDgModuleMorphism", IsCapCategoryMorphism );
DeclareAttribute( "DgModuleAction", IsRightDgModule );
DeclareAttribute( "DgModuleComponents", IsRightDgModuleMorphism );
DeclareOperationWithCache( "DgModuleHomCoordinates", [ IsRightDgModule, IsRightDgModule ] );

#! @Description
#! Right modules over a finite rational DG category C with homogeneous
#! external bases. Values are bounded total complexes of rational rows.
#! @Arguments C
DeclareAttribute( "RightDgModules", IsCapCategory );

#! @Description
#! Return the specific total category of row complexes used for module
#! values. Use this instance when constructing the complexes of a module.
#! @Arguments R
DeclareAttribute( "DgModuleValueCategory", IsRightDgModuleCategory );

#! @Description
#! Construct a right module from values in vertex order and an action
#! function on original basis arrows, reversing endpoints. Extend linearly
#! and check units, grading, differential and all composable basis pairs.
#! Return fail for incompatible images. ObjectDatum returns the DG functor.
#! @Arguments C, values, action
DeclareOperation( "RightDgModuleOrFail", [ IsCapCategory, IsList, IsFunction ] );

#! @Description
#! Evaluate the module on an object or an original arrow.
#! @Arguments M, X
DeclareOperation( "DgModuleAt", [ IsRightDgModule, IsCapCategoryCell ] );

#! @Description
#! Evaluate a module map at a vertex of the original category.
#! @Arguments t, X
DeclareOperation( "DgComponentAt", [ IsRightDgModuleMorphism, IsCapCategoryObject ] );

#! @Section Enriched Yoneda
#! @Description
#! The strict DG functor sending A to the right module of paths into A.
#! @Arguments C
DeclareAttribute( "DgYonedaEmbedding", IsCapCategory );
DeclareAttribute( "DgRepresentingObject", IsRightDgModule );

#! @Description
#! Evaluate a map from a representable at its identity. The result is a
#! total map from the ground unit to the module value at that vertex.
#! @Arguments t
DeclareAttribute( "DgYonedaEvaluation", IsRightDgModuleMorphism );

#! @Description
#! Recover the unique original arrow inducing a map between representables.
#! @Arguments t
DeclareAttribute( "DgYonedaPreimage", IsRightDgModuleMorphism );

#! @Description
#! Extend a total element v from the distinguished unit to M(A) to
#! a module map from the representable at A to M, inverse to evaluation.
#! @Arguments A, M, v
DeclareOperation( "DgYonedaExtension", [ IsCapCategoryObject, IsRightDgModule, IsTotalDgMorphism ] );
