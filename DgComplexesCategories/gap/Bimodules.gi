# SPDX-License-Identifier: GPL-2.0-or-later

# A right module over the opposite of E has action domain E itself.
InstallMethodWithCache( DgBimodules, [ IsCapCategory, IsCapCategory ],
    { A, B } -> RightDgModules( DgOpposite( DgTensorProduct( DgOpposite( A ), B ) ) ) );

InstallMethod( DgBimoduleAt, [ IsRightDgModule, IsCapCategoryCell, IsCapCategoryCell ],
  function ( M, x, y )
    local F, E;
    F := ObjectDatum( M );
    E := SourceOfFunctor( F );
    if not IsDgTensorProductCategory( E ) or
       not IsIdenticalObj( DgTensorFactors( E )[1], DgOpposite( CapCategory( x ) ) ) or
       not IsIdenticalObj( DgTensorFactors( E )[2], CapCategory( y ) ) then
        Error( "expected cells of the two bimodule factors in order" );
    fi;
    return ApplyFunctor( F, DgTensorProduct( DgOpposite( x ), y ) );
end );

InstallMethod( DgComponentAt, [ IsRightDgModuleMorphism, IsCapCategoryObject, IsCapCategoryObject ],
    { t, X, Y } -> DgComponentAt( t, DgOpposite( DgTensorProduct( DgOpposite( X ), Y ) ) ) );

BindGlobal( "_DG_BIMODULE_VALUE", function ( value, pair )
    local factors;
    factors := ObjectDatum( pair );
    return value( DgOpposite( factors[1] ), factors[2] );
end );

InstallMethod( DgBimoduleOrFail, [ IsCapCategory, IsCapCategory, IsFunction, IsFunction ],
  function ( A, B, value, action )
    local C, values, image;
    C := UnderlyingCategory( DgBimodules( A, B ) );
    values := List( SetOfObjectsOfCategory( C ), X -> _DG_BIMODULE_VALUE( value, DgOpposite( X ) ) );
    # RightDgModuleOrFail requests just the pure tensor basis vectors.
    image := function ( a )
        local term;
        term := _DG_TENSOR_TERMS( DgOpposite( a ) )[1];
        return action( DgOpposite( term[2] ), term[3] );
    end;
    return RightDgModuleOrFail( C, values, image );
end );

InstallMethod( DgHomBifunctor, [ IsCapCategory and IsDgCategory ],
  function ( C )
    local Y, F, value, action;
    Y := DgYonedaEmbedding( C );
    F := CapFunctor( "Enriched Hom", DgEnvelopingCategory( C ),
        DgModuleValueCategory( DgBimodules( C, C ) ) );
    value := { X, A } -> DgModuleAt( ApplyFunctor( Y, A ), X );
    AddObjectFunction( F, pair -> _DG_BIMODULE_VALUE( value, pair ) );
    # Act in the first variable before the second to avoid a tensor swap.
    action := function ( a, b )
        local u, v;
        u := DgModuleAt( ApplyFunctor( Y, Source( b ) ), DgOpposite( a ) );
        v := DgComponentAt( ApplyFunctor( Y, b ), DgOpposite( Range( a ) ) );
        return PreCompose( u, v );
    end;
    AddMorphismFunction( F, { U, f, V } -> _DG_TENSOR_EXTEND( U, V, f, action ) );
    SetIsDgFunctor( F, true );
    return F;
end );

InstallMethod( DiagonalDgBimodule, [ IsCapCategory and IsDgCategory ],
    C -> ObjectConstructor( DgBimodules( C, C ), DgHomBifunctor( C ) ) );
