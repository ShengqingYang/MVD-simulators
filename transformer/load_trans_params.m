function [L_trans_Dayu, R_trans_Dayu] = load_trans_params(databankPath, transName)
ostype         = evalin("base", "osType");
if ostype == "windows"
  L_trans_Dayu = load(databankPath + "\transformer\" + transName + "\lTrans.mat", "L_trans_Dayu").L_trans_Dayu;
  R_trans_Dayu = load(databankPath + "\transformer\" + transName + "\rTrans.mat", "R_trans_Dayu").R_trans_Dayu;
else
  L_trans_Dayu = load(databankPath + "/transformer/" + transName + "/lTrans.mat", "L_trans_Dayu").L_trans_Dayu;
  R_trans_Dayu = load(databankPath + "/transformer/" + transName + "/rTrans.mat", "R_trans_Dayu").R_trans_Dayu;
end

end