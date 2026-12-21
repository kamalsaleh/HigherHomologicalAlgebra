# SPDX-License-Identifier: GPL-2.0-or-later
LoadPackage( "DgCategories" );
TestDirectory( DirectoriesPackageLibrary( "DgCategories", "tst" ),
    rec( exitGAP := true, testOptions := rec( compareFunction := "uptowhitespace" ) ) );
FORCE_QUIT_GAP( 1 );
