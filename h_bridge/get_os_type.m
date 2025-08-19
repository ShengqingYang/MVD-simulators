function osType = get_os_type()
%GET_OS_TYPE 此处显示有关此函数的摘要
%   此处显示详细说明
if ispc == true
  osType = "windows";
else
  osType = "linux";
end

