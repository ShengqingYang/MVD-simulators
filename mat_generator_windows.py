import pandas as pd
import matplotlib.pyplot as plt
import scipy.io as scio
import sys
import os

def mat_generator(transFilePath, transMatPath):
    transFilePath, transMatPath = str(transFilePath), str(transMatPath)
    for filename in os.listdir(str(transFilePath)):
        # print(filename)
        sheetname = filename.split('.')[0]
        # print(sheetname)
        try:
            df_0 = pd.read_excel(transFilePath + '\\' + filename, header=0)
            # print(df_0)
            if os.path.exists(transMatPath) == False:
                os.makedirs(transMatPath)
            mat = scio.savemat(transMatPath + '\\' + sheetname + '.mat', {'data':df_0.values, 'cols':list(df_0.columns)})
            
        except Exception:
            # print("aaa")
            return
    # save_name = scio.savemat('./saved_name.mat', {'saved_name':see_which + '_mat/' + sheetname + '.mat'})

if __name__ == '__main__':
    mat_generator(sys.argv[1], sys.argv[2]);