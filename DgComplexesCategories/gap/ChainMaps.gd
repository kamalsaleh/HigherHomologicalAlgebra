# SPDX-License-Identifier: GPL-2.0-or-later
# DgComplexesCategories: Category of graded (co)chain complexes of an additive category
#
# Declarations
#

DeclareCategory( "IsDgComplexMorphism", IsCapCategoryMorphism );
DeclareCategory( "IsDgCochainComplexMorphism", IsDgComplexMorphism );

DeclareOperation( "DgCochainComplexMorphism", [ IsDgCochainComplex, IsDgCochainComplex, IsInt, IsZFunction ] );
DeclareOperation( "DgCochainComplexMorphism", [ IsDgCochainComplex, IsDgCochainComplex, IsInt, IsZFunction, IsInt, IsInt ] );

DeclareOperation( "DgCochainComplexMorphism", [ IsDgCochainComplex, IsDgCochainComplex, IsInt, IsDenseList, IsInt ] );

DeclareAttribute( "DegreeOfDgComplexMorphism", IsDgComplexMorphism );

CapJitAddTypeSignature( "DegreeOfDgComplexMorphism", [ IsDgComplexMorphism ], IsInt );

DeclareAttribute( "Differential", IsDgComplexMorphism );

DeclareProperty( "IsClosedDgComplexMorphism", IsDgComplexMorphism );
DeclareProperty( "IsClosedDgComplexMorphismInDegreeZero", IsDgComplexMorphism );

DeclareProperty( "IsExactDgComplexMorphism", IsDgComplexMorphism );
DeclareProperty( "IsExactDgComplexMorphismInDegreeZero", IsDgComplexMorphism );

DeclareAttribute( "WitnessForExactnessOfDgComplexMorphism", IsDgComplexMorphism );

DeclareAttribute( "Morphisms", IsDgComplexMorphism );
KeyDependentOperation( "MorphismAt", IsDgComplexMorphism, IsInt, ReturnTrue );

DeclareOperation( "\[\]", [ IsDgComplexMorphism, IsInt ] );

CapJitAddTypeSignature( "\[\]", [ IsDgComplexMorphism, IsInt ], function ( input_types )
    
    return CapJitDataTypeOfMorphismOfCategory( UnderlyingCategory( input_types[1].category ) );
    
end );

DeclareAttribute( "UpperBoundOfDgComplexMorphism", IsDgComplexMorphism );

CapJitAddTypeSignature( "UpperBoundOfDgComplexMorphism", [ IsDgComplexMorphism ], IsInt );

DeclareAttribute( "LowerBoundOfDgComplexMorphism", IsDgComplexMorphism );

CapJitAddTypeSignature( "LowerBoundOfDgComplexMorphism", [ IsDgComplexMorphism ], IsInt );

DeclareOperation( "Display", [ IsDgComplexMorphism, IsInt, IsInt ] );
