# SPDX-License-Identifier: GPL-2.0-or-later

# The normal paths are recorded in BasisOfExternalHom order.
BindGlobal( "_DG_PATH_BLOCK", function ( P, X, Y )
    local vertices, s, t;
    vertices := SetOfObjects( P );
    s := Position( vertices, X );
    t := Position( vertices, Y );
    return Filtered( DgPathModel( P ).paths, p -> p[1] = s and p[2] = t );
end );

BindGlobal( "_DG_EVALUATE_PATH", function ( X, arrows, derivatives, word )
    local f, i;
    f := IdentityMorphism( X );
    for i in word do
        if i > 0 then
            f := PreCompose( f, arrows[i] );
        else
            f := PreCompose( f, derivatives[-i] );
        fi;
    od;
    return f;
end );

InstallMethod( PresentedDgCategoryOrFail, [ IsList, IsList, IsList ],
  function ( names, arrows, relations )
    return _dgcomplexes_WithChosenPathModel( names, arrows, relations, _dgcomplexes_NormalPathsOrFail,
      function ( names, arrows, relations, model )
        local P, E, m, gens, derive, extend;
        E := List( arrows, a -> Concatenation( a[2], [ a[3] ] ) );
        P := WrapperCategory( model.quotient, rec( name := "Presented DG category",
            category_filter := IsPresentedDgCategory ) : FinalizeCategory := false );
        SetIsDgCategory( P, true );
        SetDgPathModel( P, model );
        SetDgPresentationData( P, Immutable( [ names, arrows, relations ] ) );
        m := Length( E );
        gens := List( [1..2*m], i -> AsMorphismInWrapperCategory( P,
            model.quotient.(Concatenation( "u", String( i ) )) ) );
        derive := function ( X, Y, p )
            local terms;
            terms := _dgcomplexes_DeriveWord( E, p[4] );
            return LinearCombinationOfMorphisms( P, X, List( terms, z -> z[1] ),
                List( terms, z -> _DG_EVALUATE_PATH( X, gens, gens{[m+1..2*m]}, z[2] ) ), Y );
        end;
        extend := function ( f, action )
            local X, Y;
            X := Source( f );
            Y := Range( f );
            return LinearCombinationOfMorphisms( P, X, CoefficientsOfMorphism( f ),
                ListN( _DG_PATH_BLOCK( P, X, Y ), BasisOfExternalHom( X, Y ), action ), Y );
        end;
        AddDegreeHullOfMorphism( P, { P, f } ->
            Set( _DG_PATH_BLOCK( P, Source( f ), Range( f ) ), p -> p[3] ) );
        AddHomogeneousComponentOfMorphism( P, { P, f, n } ->
            extend( f, function ( p, b )
                if p[3] = n then
                    return b;
                fi;
                return ZeroMorphism( Source( b ), Range( b ) );
            end ) );
        AddDifferentialOfMorphism( P, { P, f } ->
            extend( f, { p, b } -> derive( Source( f ), Range( f ), p ) ) );
        Finalize( P );
        return P;
      end );
end );

InstallMethod( PresentedDgCategory, [ IsList, IsList, IsList ],
  function ( names, arrows, relations )
    local P;
    P := PresentedDgCategoryOrFail( names, arrows, relations );
    if P = fail then
        Error( "no finite normal path basis for this DG presentation" );
    fi;
    return P;
end );

InstallMethod( DgGenerator, [ IsPresentedDgCategory, IsString ],
  function ( P, name )
    local data, i;
    data := DgPresentationData( P );
    i := Position( data[1], name );
    if i <> fail then
        return SetOfObjects( P )[i];
    fi;
    i := Position( List( data[2], a -> a[1] ), name );
    if i = fail then
        Error( "unknown DG generator ", name );
    fi;
    return AsMorphismInWrapperCategory( P, DgPathModel( P ).quotient.(Concatenation( "u", String( i ) )) );
end );

InstallMethod( DgRealizationFunctor, [ IsPresentedDgCategory ],
  function ( P )
    local data, S, T, arrows, derivatives, F;
    data := DgPresentationData( P );
    S := _dgcomplexes_RealizePaths( data[1], data[2], data[3], DgPathModel( P ) );
    T := TotalDgCategory( S );
    arrows := List( data[2], a -> DgGenerator( T, a[1] ) );
    derivatives := List( arrows, DifferentialOfMorphism );
    F := CapFunctor( "Evaluation of normal DG paths", P, T );
    AddObjectFunction( F, X -> SetOfObjectsOfCategory( T )[Position( SetOfObjects( P ), X )] );
    AddMorphismFunction( F, { U, f, V } ->
        LinearCombinationOfMorphisms( T, U, CoefficientsOfMorphism( f ),
            List( _DG_PATH_BLOCK( P, Source( f ), Range( f ) ),
                p -> _DG_EVALUATE_PATH( U, arrows, derivatives, p[4] ) ), V ) );
    SetIsDgFunctor( F, true );
    return F;
end );

InstallMethod( InverseDgRealizationFunctor, [ IsPresentedDgCategory ],
  function ( P )
    local F, T, G, inverse;
    F := DgRealizationFunctor( P );
    T := RangeOfFunctor( F );
    inverse := List( SetOfObjects( P ), X -> List( SetOfObjects( P ), function ( Y )
        local B;
        B := BasisOfExternalHom( X, Y );
        if IsEmpty( B ) then
            return [];
        fi;
        return Inverse( List( B, b -> CoefficientsOfMorphism( ApplyFunctor( F, b ) ) ) );
    end ) );
    G := CapFunctor( "Recovery of normal DG paths", T, P );
    AddObjectFunction( G, U -> SetOfObjects( P )[Position( SetOfObjectsOfCategory( T ), U )] );
    AddMorphismFunction( G, function ( X, f, Y )
        local M;
        M := inverse[Position( SetOfObjects( P ), X )][Position( SetOfObjects( P ), Y )];
        if IsEmpty( M ) then
            return ZeroMorphism( X, Y );
        fi;
        return LinearCombinationOfMorphisms( P, X, CoefficientsOfMorphism( f ) * M,
            BasisOfExternalHom( X, Y ), Y );
    end );
    SetIsDgFunctor( G, true );
    return G;
end );
