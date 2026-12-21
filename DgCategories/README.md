# DgCategories

This GAP package adds finitely supported graded and differential graded
categories to CAP. It needs only CAP and its dependencies at runtime.

~~~gap
LoadPackage( "DgCategories" );
A := CubicGradedCategory( true );;
v := ObjectConstructor( A, 1 );;
x := MorphismConstructor( A, v, [ 0, 1, 0 ], v );;
DifferentialOfMorphism( x ) = PreCompose( x, x );
~~~

See [the cubic algebra](examples/Cubic.g) for a one-object example and
[total complexes](../DgComplexesCategories/examples/TotalDoctrine.g)
for an independent implementation. The ordinary opposite preserves grading.
A signed DG opposite is outside the current interface.
