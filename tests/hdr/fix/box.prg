#include "box.ch"

PROCEDURE Main()
   ? LTrim( Str( Len( B_SINGLE ) ) ) + "," + LTrim( Str( Asc( B_SINGLE ) ) ) + "," + LTrim( Str( Asc( Right( B_SINGLE, 1 ) ) ) )
   ? LTrim( Str( Len( B_DOUBLE ) ) ) + "," + LTrim( Str( Asc( B_DOUBLE ) ) ) + "," + LTrim( Str( Asc( Right( B_DOUBLE, 1 ) ) ) )
   ? LTrim( Str( Len( B_SINGLE_DOUBLE ) ) ) + "," + LTrim( Str( Asc( B_SINGLE_DOUBLE ) ) ) + "," + LTrim( Str( Asc( Right( B_SINGLE_DOUBLE, 1 ) ) ) )
   ? LTrim( Str( Len( B_DOUBLE_SINGLE ) ) ) + "," + LTrim( Str( Asc( B_DOUBLE_SINGLE ) ) ) + "," + LTrim( Str( Asc( Right( B_DOUBLE_SINGLE, 1 ) ) ) )
   ? LTrim( Str( Len( HB_B_SINGLE_UNI ) ) ) + "," + LTrim( Str( Asc( HB_B_SINGLE_UNI ) ) ) + "," + LTrim( Str( Asc( Right( HB_B_SINGLE_UNI, 1 ) ) ) )
   ? LTrim( Str( Len( HB_B_DOUBLE_UNI ) ) ) + "," + LTrim( Str( Asc( HB_B_DOUBLE_UNI ) ) ) + "," + LTrim( Str( Asc( Right( HB_B_DOUBLE_UNI, 1 ) ) ) )
   ? LTrim( Str( Len( HB_B_SINGLE_DOUBLE_UNI ) ) ) + "," + LTrim( Str( Asc( HB_B_SINGLE_DOUBLE_UNI ) ) ) + "," + LTrim( Str( Asc( Right( HB_B_SINGLE_DOUBLE_UNI, 1 ) ) ) )
   ? LTrim( Str( Len( HB_B_DOUBLE_SINGLE_UNI ) ) ) + "," + LTrim( Str( Asc( HB_B_DOUBLE_SINGLE_UNI ) ) ) + "," + LTrim( Str( Asc( Right( HB_B_DOUBLE_SINGLE_UNI, 1 ) ) ) )
   RETURN
