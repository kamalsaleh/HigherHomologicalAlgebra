# SPDX-License-Identifier: GPL-2.0-or-later

# Delegate the actual composition and identity to CAP's category of categories.
InstallMethod( IdentityFunctor, [ IsCapCategory and IsDgCategory ],
  function ( C )
    local F;
    F := IdentityMorphism( AsCatObject( C ) );
    SetIsDgFunctor( F, true );
    return F;
end );

InstallMethod( PreCompose, [ IsCapFunctor and IsDgFunctor, IsCapFunctor and IsDgFunctor ],
  function ( F, G )
    local FG;
    FG := PreCompose( CapCategory( F ), F, G );
    SetIsDgFunctor( FG, true );
    return FG;
end );

InstallMethod( RespectsDgStructureOnMorphism, [ IsCapFunctor, IsCapCategoryMorphism ],
  function ( F, f )
    local g;
    if not IsIdenticalObj( SourceOfFunctor( F ), CapCategory( f ) ) then
        return false;
    fi;
    g := ApplyFunctor( F, f );
    return IsCongruentForMorphisms( ApplyFunctor( F, DifferentialOfMorphism( f ) ), DifferentialOfMorphism( g ) )
        and ForAll( Union( DegreeHullOfMorphism( f ), DegreeHullOfMorphism( g ) ), n ->
            IsCongruentForMorphisms( ApplyFunctor( F, HomogeneousComponentOfMorphism( f, n ) ),
                HomogeneousComponentOfMorphism( g, n ) ) );
end );

InstallMethod( IsDgNaturalOnMorphism,
    [ IsCapFunctor, IsCapFunctor, IsCapCategoryMorphism, IsCapCategoryMorphism, IsCapCategoryMorphism ],
  function ( F, G, f, u, v )
    local a, b, square;
    if not ForAll( [ F, G ], H -> IsIdenticalObj( SourceOfFunctor( H ), CapCategory( f ) ) and
        IsIdenticalObj( RangeOfFunctor( H ), CapCategory( u ) ) ) or
        not IsIdenticalObj( CapCategory( u ), CapCategory( v ) ) then
        return false;
    fi;
    a := ApplyFunctor( F, f );
    b := ApplyFunctor( G, f );
    if Source( u ) <> Source( a ) or Range( u ) <> Source( b ) or
       Source( v ) <> Range( a ) or Range( v ) <> Range( b ) then
        return false;
    fi;
    square := function ( n )
        local right;
        right := b;
        if IsOddInt( n ) then
            right := GradingInvolution( b );
        fi;
        return IsCongruentForMorphisms( PreCompose( a, HomogeneousComponentOfMorphism( v, n ) ),
            PreCompose( HomogeneousComponentOfMorphism( u, n ), right ) );
    end;
    return ForAll( Union( DegreeHullOfMorphism( u ), DegreeHullOfMorphism( v ) ), square );
end );
