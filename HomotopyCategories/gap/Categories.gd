# SPDX-License-Identifier: GPL-2.0-or-later
# HomotopyCategories: Homotopy categories of additive categories
#
# Declarations
#
#

DeclareCategory( "IsHomotopyCategory", IsQuotientCategory );

DeclareCategory( "IsHomotopyCategoryByCochains", IsHomotopyCategory );
DeclareCategory( "IsHomotopyCategoryByChains", IsHomotopyCategory );


DeclareAttribute( "HomotopyCategoryByCochains", IsCapCategory );
DeclareAttribute( "HomotopyCategoryByChains", IsCapCategory );

DeclareAttribute( "DefiningCategory", IsHomotopyCategory );

#! @Chapter Homotopy categories
#! @Section Splitting idempotents in bounded complexes
#! For a strict projector, <C>IdempotentSplitting</C> restricts the
#! differential to the degreewise images. In the homotopy category a
#! representative need only be idempotent modulo null-homotopic maps.
#! The quotient derivation first lifts it to a strict projector.
#! Finite-dimensional endomorphism computations here require bounded
#! complexes, even though a certified strict projector can be split
#! degreewise without enumerating its support.
#! @InsertChunk HomotopyKrullSchmidt
