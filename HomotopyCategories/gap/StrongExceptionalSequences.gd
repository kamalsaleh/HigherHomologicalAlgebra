# SPDX-License-Identifier: GPL-2.0-or-later
# HomotopyCategories: Homotopy categories of additive categories
#
# Declarations
#
DeclareCategory( "IsStrongExceptionalSequence", IsCapFullSubcategory );

#! @Chapter Homotopy categories
#! @Section Strong exceptional sequences and tilting
#! @Description
#! Check the given order on a nonempty list of bounded cochain complexes
#! over a field. Each endomorphism space must be one-dimensional, with
#! no shifted self maps and no maps backwards in any degree.
#! @Arguments objects
DeclareOperation( "IsExceptionalSequenceOfObjects", [ IsList ] );

#! @Description
#! Additionally require all nonzero shifted Hom spaces to vanish.
#! @Arguments objects
DeclareOperation( "IsStrongExceptionalSequenceOfObjects", [ IsList ] );

#! @Description
#! Construct the full subcategory in the given order after checking
#! strong exceptionality of bounded cochain complexes. Fullness is separate.
#! For ordinary objects (e.g. copresheaves), only the degree-zero conditions
#! are checked. The caller must ensure Ext vanishing in positive degrees.
#! Such inputs do not receive the strong exceptional sequence filter.
#! @Arguments objects
DeclareGlobalFunction( "CreateStrongExceptionalSequence" );

#! @Description
#! Test generation of the bounded homotopy category by computing remainders
#! of stalks of additive generators. Return fail if generators are unavailable.
#! @Arguments seq
DeclareAttribute( "IsFullStrongExceptionalSequenceOrFail", IsStrongExceptionalSequence );

#! @Description
#! Test a bounded cochain complex or a list of its summands for tilting.
#! Nonzero shifted morphisms disprove rigidity. For generation use a full
#! strong exceptional ordering of the distinct summands. Return fail if
#! this criterion does not apply or a required decomposition is unavailable.
#! @Arguments T
DeclareOperation( "IsTiltingComplexOrFail", [ IsHomotopyCategoryByCochainsObject ] );
DeclareOperation( "IsTiltingComplexOrFail", [ IsList ] );

KeyDependentOperation( "IrreducibleMorphisms", IsCapFullSubcategory, IsList, ReturnTrue );

DeclareOperation( "DataOfYonedaEmbeddingOnObjectRelativeToStrongExceptionalSequence", [ IsCapFullSubcategory, IsCapCategoryObject ] );
DeclareOperation( "DataOfYonedaEmbeddingOnMorphismRelativeToStrongExceptionalSequence", [ IsCapFullSubcategory, IsCapCategoryMorphism ] );

DeclareOperation( "DataOfExceptionalCover", [ IsCapFullSubcategory, IsCapCategoryObject ] );
DeclareOperation( "ExceptionalCover", [ IsCapFullSubcategory, IsCapCategoryObject ] );
#DeclareOperation( "MorphismBetweenExceptionalCovers", [ IsCapFullSubcategory, IsCapCategoryMorphism ] );

DeclareOperation( "PossibileExceptionalShifts", [ IsCapFullSubcategory, IsHomotopyCategoryObject ] );
DeclareOperation( "ExceptionalShifts", [ IsCapFullSubcategory, IsHomotopyCategoryObject ] );
DeclareOperation( "MaximalExceptionalShift", [ IsCapFullSubcategory, IsHomotopyCategoryObject ] );
DeclareOperation( "DataOfExceptionalReplacement", [ IsCapFullSubcategory, IsHomotopyCategoryObject ] );
DeclareOperation( "ExceptionalReplacement", [ IsCapFullSubcategory, IsHomotopyCategoryObject, IsBool ] );
DeclareOperation( "InterpretExceptionalReplacementAsObjectInHomotopyCategoryOfAdditiveClosure", [ IsCapFullSubcategory, IsHomotopyCategoryObject ] );
DeclareOperation( "IsomorphismFromConvolutionOfExceptionalReplacement", [ IsCapFullSubcategory, IsHomotopyCategoryObject ] );
DeclareOperation( "RemainderOfObjectRelativeToStrongExceptionalSequence", [ IsCapFullSubcategory, IsHomotopyCategoryObject ] );
DeclareAttribute( "TriangulatedSubcategory", IsCapFullSubcategory );

DeclareAttribute( "ConvolutionFunctor", IsCapFullSubcategory );
DeclareAttribute( "ConvolutionFunctorFromHomotopyCategoryOfAdditiveClosureOfAbstractionAlgebroid", IsCapFullSubcategory );

#! @Description
#! Right adjoint of convolution on bounded complexes. Morphisms are lifted
#! recursively through the exceptional approximations using standard cocone
#! morphisms. The resulting homotopy class is independent of the lifts.
#! The counit is invertible on the generated triangulated subcategory.
#! @Arguments seq
DeclareAttribute( "ReplacementFunctor", IsCapFullSubcategory );
DeclareAttribute( "ReplacementFunctorIntoHomotopyCategoryOfAdditiveClosureOfAbstractionAlgebroid", IsCapFullSubcategory );

DeclareAttribute( "CounitOfConvolutionReplacementAdjunction", IsCapFullSubcategory );
#! @Description
#! The unit at $C$ is the adjoint transpose of the identity on $F(C)$.
#! It is computed by lifting along the exceptional approximations of $F(C)$,
#! carrying the homotopy from each lift into the next degree.
#! @Arguments seq
DeclareAttribute( "UnitOfConvolutionReplacementAdjunction", IsCapFullSubcategory );

#! @InsertChunk TiltingA3

#! @Section Mutation of tilting complexes
#! @Description
#! Replace the summand at the one-based position <A>i</A> by the cone of
#! its minimal left approximation by the other summands. Supply a checked
#! strong exceptional sequence <A>seq</A> or its ordered list of complexes.
#! The record contains <C>approximation</C>, its <C>components</C>, the
#! exchange <C>triangle</C>, the <C>replacement</C> and the new
#! <C>summands</C> in the original order. The triangle preserves the thick
#! subcategory generated by the summands. Thus <C>is_tilting</C> is true
#! precisely for a full input and a rigid result, and fail if generation
#! is undecided and rigidity holds. A nonzero shifted Hom gives an
#! <C>obstruction</C> with source and target indices, shift and morphism.
#! Otherwise <C>obstruction</C> is fail. The field <C>sequence</C> gives
#! a strong exceptional reordering when available and fail otherwise.
#! Use <C>replacement_index</C> in this new ordering for the reverse mutation.
#! The indices in <C>obstruction</C> always refer to <C>summands</C>.
#! @Arguments seq, i
DeclareOperation( "LeftTiltingMutation", [ IsStrongExceptionalSequence, IsPosInt ] );
DeclareOperation( "LeftTiltingMutation", [ IsList, IsPosInt ] );

#! @Description
#! Use the minimal right approximation and inverse rotation of its
#! standard triangle. The replacement is the first object of the exchange
#! triangle. The return format agrees with <C>LeftTiltingMutation</C>.
#! @Arguments seq, i
DeclareOperation( "RightTiltingMutation", [ IsStrongExceptionalSequence, IsPosInt ] );
DeclareOperation( "RightTiltingMutation", [ IsList, IsPosInt ] );
