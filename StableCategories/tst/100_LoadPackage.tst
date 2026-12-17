# SPDX-License-Identifier: GPL-2.0-or-later
# StableCategories: Stable categories of additive categories
#
# This file tests if the package can be loaded without errors or warnings.
#
# do not load suggested dependencies automatically
gap> PushOptions( rec( OnlyNeeded := true ) );
gap> package_loading_info_level := InfoLevel( InfoPackageLoading );;
gap> SetInfoLevel( InfoPackageLoading, PACKAGE_ERROR );;
gap> LoadPackage( "IO_ForHomalg", false );
true
gap> LoadPackage( "StableCategories", false );
true
gap> SetInfoLevel( InfoPackageLoading, PACKAGE_INFO );;
gap> LoadPackage( "IO_ForHomalg" );
true
gap> LoadPackage( "StableCategories" );
true
gap> SetInfoLevel( InfoPackageLoading, package_loading_info_level );;
gap> PopOptions( );
gap> HOMALG_IO.show_banners := false;;

# homalg installs a method on Shift after TriangulatedCategories wraps it.
gap> old_debug_level := InfoLevel( InfoDebug );;
gap> SetInfoLevel( InfoDebug, 0 );;
gap> LoadPackage( "FunctorCategories", false );
true
gap> SetInfoLevel( InfoDebug, old_debug_level );;
