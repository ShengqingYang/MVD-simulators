#ifndef RTW_HEADER_hb_simulink_9_level_cap_host_h__
#define RTW_HEADER_hb_simulink_9_level_cap_host_h__
#ifdef HOST_CAPI_BUILD
#include "rtw_capi.h"
#include "rtw_modelmap_simtarget.h"
typedef struct { rtwCAPI_ModelMappingInfo mmi ; }
hb_simulink_9_level_host_DataMapInfo_T ;
#ifdef __cplusplus
extern "C" {
#endif
void hb_simulink_9_level_host_InitializeDataMapInfo (
hb_simulink_9_level_host_DataMapInfo_T * dataMap , const char * path ) ;
#ifdef __cplusplus
}
#endif
#endif
#endif
