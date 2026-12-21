# SPDX-License-Identifier: GPL-2.0-or-later

BindGlobal( "DG_CATEGORIES_METHOD_NAME_RECORD", rec(
    DegreeHullOfMorphism := rec(
        filter_list := [ "category", "morphism" ],
        return_type := "list_of_integers",
        dual_postprocessor_func_string := "degrees -> degrees",
        dual_operation := "DegreeHullOfMorphism" ),
    HomogeneousComponentOfMorphism := rec(
        filter_list := [ "category", "morphism", "integer" ],
        input_arguments_names := [ "cat", "f", "n" ],
        output_source_getter_string := "Source( f )",
        output_range_getter_string := "Range( f )",
        return_type := "morphism",
        dual_operation := "HomogeneousComponentOfMorphism",
        dual_arguments_reversed := false ),
    NonZeroDegreesOfMorphism := rec(
        filter_list := [ "category", "morphism" ],
        return_type := "list_of_integers",
        dual_postprocessor_func_string := "degrees -> degrees",
        dual_operation := "NonZeroDegreesOfMorphism" ),
    IsHomogeneousMorphism := rec(
        filter_list := [ "category", "morphism" ],
        return_type := "bool",
        dual_operation := "IsHomogeneousMorphism" ),
    GradingInvolution := rec(
        filter_list := [ "category", "morphism" ],
        input_arguments_names := [ "cat", "f" ],
        output_source_getter_string := "Source( f )",
        output_range_getter_string := "Range( f )",
        return_type := "morphism",
        dual_operation := "GradingInvolution" ),
    DifferentialOfMorphism := rec(
        filter_list := [ "category", "morphism" ],
        input_arguments_names := [ "cat", "f" ],
        output_source_getter_string := "Source( f )",
        output_range_getter_string := "Range( f )",
        return_type := "morphism" ),
    DegreeHullOfDgHom := rec(
        filter_list := [ "category", "object", "object" ],
        return_type := "list_of_integers" ),
    IsExactDgMorphism := rec(
        filter_list := [ "category", "morphism" ],
        return_type := "bool" ),
    WitnessForExactnessOfDgMorphismOrFail := rec(
        filter_list := [ "category", "morphism" ],
        input_arguments_names := [ "cat", "f" ],
        output_source_getter_string := "Source( f )",
        output_range_getter_string := "Range( f )",
        return_type := "morphism",
        may_return_fail := true ),
    IsClosedDgMorphism := rec(
        filter_list := [ "category", "morphism" ],
        return_type := "bool" )
) );

CAP_INTERNAL_ENHANCE_NAME_RECORD( DG_CATEGORIES_METHOD_NAME_RECORD );
CAP_INTERNAL_GENERATE_DECLARATIONS_AND_INSTALLATIONS_FROM_METHOD_NAME_RECORD(
    DG_CATEGORIES_METHOD_NAME_RECORD, "DgCategories", "MethodRecord",
    "Graded and differential graded categories", "Add-methods" );
CAP_INTERNAL_REGISTER_METHOD_NAME_RECORD_OF_PACKAGE( DG_CATEGORIES_METHOD_NAME_RECORD, "DgCategories" );
CAP_INTERNAL_INSTALL_ADDS_FROM_RECORD( DG_CATEGORIES_METHOD_NAME_RECORD );
