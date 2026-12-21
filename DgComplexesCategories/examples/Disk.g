# SPDX-License-Identifier: GPL-2.0-or-later

#! @BeginChunk DgDisk
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );;
V := CategoryOfRows( HomalgFieldOfRationals( ) );;
dg := DgCochainComplexCategory( V );;
u := IdentityMorphism( CategoryOfRowsObject( V, 1 ) );;
disk := DgCochainComplex( dg, [ u ], -1 );;
h := DgCochainComplexMorphism( disk, disk, -1, [ u ], 0 );;
Differential( h ) = IdentityMorphism( disk );
#! true
#! @EndExample
#! @EndChunk
