#include "hb_simulink_9_level_capi_host.h"
static hb_simulink_9_level_host_DataMapInfo_T root;
static int initialized = 0;
__declspec( dllexport ) rtwCAPI_ModelMappingInfo *getRootMappingInfo()
{
    if (initialized == 0) {
        initialized = 1;
        hb_simulink_9_level_host_InitializeDataMapInfo(&(root), "hb_simulink_9_level");
    }
    return &root.mmi;
}

rtwCAPI_ModelMappingInfo *mexFunction(){return(getRootMappingInfo());}
