# SPDX-License-Identifier: GPL-2.0-or-later
#! @Description
#! Explore both directions from an indecomposable object up to a nonnegative
#! distance. Vertices are indexed from 1. Only interior vertices are expanded.
#! Each mesh stores the two maps through every middle summand, even when
#! its opposite endpoint lies outside the window. An unresolved direction
#! records a failed computation. A missing translation or suspension index
#! means that its image was not identified in this window.
DeclareOperation( "AuslanderReitenComponent", [ IsCapCategoryObject, IsInt ] );
DeclareGlobalFunction( "DotOfAuslanderReitenComponent" );
