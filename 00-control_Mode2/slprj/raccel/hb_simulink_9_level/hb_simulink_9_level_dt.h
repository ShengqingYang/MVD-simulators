#include "ext_types.h"
static DataTypeInfo rtDataTypeInfoTable [ ] = { { "real_T" , 0 , 8 } , {
"real32_T" , 1 , 4 } , { "int8_T" , 2 , 1 } , { "uint8_T" , 3 , 1 } , {
"int16_T" , 4 , 2 } , { "uint16_T" , 5 , 2 } , { "int32_T" , 6 , 4 } , {
"uint32_T" , 7 , 4 } , { "boolean_T" , 8 , 1 } , { "fcn_call_T" , 9 , 0 } , {
"int_T" , 10 , 4 } , { "pointer_T" , 11 , 8 } , { "action_T" , 12 , 8 } , {
"timer_uint32_pair_T" , 13 , 8 } , { "physical_connection" , 14 , 8 } , {
"int64_T" , 15 , 8 } , { "uint64_T" , 16 , 8 } , {
"struct_Hj9CrByDQJdvNo4enmKmZB" , 17 , 24 } , {
"struct_oelS3oJRN3v85ZyO6rQa7G" , 18 , 112 } , {
"struct_eLgyfQcxb2WnpXMf1nKTTD" , 19 , 96 } , { "int8_T" , 20 , 1 } , {
"uint8_T" , 21 , 1 } , { "uint64_T" , 22 , 8 } , { "int64_T" , 23 , 8 } , {
"uint_T" , 24 , 32 } , { "char_T" , 25 , 8 } , { "uchar_T" , 26 , 8 } , {
"time_T" , 27 , 8 } } ; static uint_T rtDataTypeSizes [ ] = { sizeof ( real_T
) , sizeof ( real32_T ) , sizeof ( int8_T ) , sizeof ( uint8_T ) , sizeof (
int16_T ) , sizeof ( uint16_T ) , sizeof ( int32_T ) , sizeof ( uint32_T ) ,
sizeof ( boolean_T ) , sizeof ( fcn_call_T ) , sizeof ( int_T ) , sizeof (
pointer_T ) , sizeof ( action_T ) , 2 * sizeof ( uint32_T ) , sizeof (
int32_T ) , sizeof ( int64_T ) , sizeof ( uint64_T ) , sizeof ( int32_T ) ,
sizeof ( int32_T ) , sizeof ( int32_T ) , sizeof ( int8_T ) , sizeof (
uint8_T ) , sizeof ( uint64_T ) , sizeof ( int64_T ) , sizeof ( uint_T ) ,
sizeof ( char_T ) , sizeof ( uchar_T ) , sizeof ( time_T ) } ; static const
char_T * rtDataTypeNames [ ] = { "real_T" , "real32_T" , "int8_T" , "uint8_T"
, "int16_T" , "uint16_T" , "int32_T" , "uint32_T" , "boolean_T" ,
"fcn_call_T" , "int_T" , "pointer_T" , "action_T" , "timer_uint32_pair_T" ,
"physical_connection" , "int64_T" , "uint64_T" ,
"struct_Hj9CrByDQJdvNo4enmKmZB" , "struct_oelS3oJRN3v85ZyO6rQa7G" ,
"struct_eLgyfQcxb2WnpXMf1nKTTD" , "int8_T" , "uint8_T" , "uint64_T" ,
"int64_T" , "uint_T" , "char_T" , "uchar_T" , "time_T" } ; static
DataTypeTransition rtBTransitions [ ] = { { ( char_T * ) ( & rtB . jexlbb4uf5
) , 0 , 0 , 2205 } , { ( char_T * ) ( & rtDW . jda0pjqfii ) , 0 , 0 , 122 } ,
{ ( char_T * ) ( & rtDW . d11qq0teyb . TimePtr ) , 11 , 0 , 1129 } , { (
char_T * ) ( & rtDW . l4nh2tugvr ) , 6 , 0 , 54 } , { ( char_T * ) ( & rtDW .
dp23ruewnt ) , 7 , 0 , 27 } , { ( char_T * ) ( & rtDW . bgtz115t11 ) , 10 , 0
, 409 } } ; static DataTypeTransitionTable rtBTransTable = { 6U ,
rtBTransitions } ; static DataTypeTransition rtPTransitions [ ] = { { (
char_T * ) ( & rtP . T_step ) , 0 , 0 , 5035849 } , { ( char_T * ) ( & rtP .
Gain1_Gain ) , 20 , 0 , 54 } , { ( char_T * ) ( & rtP . Gain3_Gain ) , 21 , 0
, 54 } } ; static DataTypeTransitionTable rtPTransTable = { 3U ,
rtPTransitions } ;
