function transformerPhaseShifts = manufacturer_transformer_phases(numLevels, useRealVals, pickWhich, plusOrMinus)
%MANUFACTURER_TRANSFORMER_PHASES 此处显示有关此函数的摘要
%   This function needs your manual setting.

switch numLevels
  case 3
    switch pickWhich
      case 1
        transformerPhaseShifts    = [ -26.66,  -20.72,   -13.98;
                                      -6.14,   -0.09,   5.967;
                                      13.813,   20.55,  26.503];
    end
  case 5
    switch pickWhich
      case 1
        oldTransformerPhaseShifts    = [ 24.24,  24.28,   24.23;
                                         11.86,  11.89,   11.85;
                                         0.13,   0.15,    0.13;
                                        -12.26, -12.24,  -12.26;
                                        -23.99, -23.99,  -24];
      case 2
        oldTransformerPhaseShifts    = [ 11.86,  11.89,  -12.26;
                                         24.24,  24.28,  -24;
                                         0.13,   0.15,   0.13;
                                        -23.99, -23.99,  24.23;
                                        -12.26, -12.24,  11.85];
      case 3
        oldTransformerPhaseShifts    = [-23.99, -23.99,  24.23;
                                        -12.26, -12.24,  11.85;
                                         0.13,   0.15,   0.13;
                                         11.86,  11.89, -12.26;
                                         24.24,  24.28, -24];
      case 4
        oldTransformerPhaseShifts    = [-12.26, -12.24,  11.85;
                                        -23.99, -23.99,  24.23;
                                         0.13,   0.15,   0.13;
                                         24.24,  24.28, -24;
                                         11.86,  11.89, -12.26];
      case 5
        oldTransformerPhaseShifts    = [-0.01, -12.24,  -48.25;
                                        -12.39, -23.99, -36.51;
                                        -24.12,   0.15, -24.12;
                                        -36.51,  24.28, -12.40;
                                        -48.24,  11.89, -0.02];
      case 6
        oldTransformerPhaseShifts    = [-30, -30,  18;
                                        -18, -18,  6;
                                        -6,  -6,  -6;
                                         6,   6,  -18;
                                         18,  18, -30];
      case 7
        oldTransformerPhaseShifts    = [-18, -18,  6;
                                        -30, -30,  18;
                                        -6,  -6,  -6;
                                         18,  18, -30;
                                         6,   6,  -18];
      case 8
        oldTransformerPhaseShifts    = [-18, -18,  30;
                                        -6,  -6,   18;
                                         6,   6,   6;
                                         18,  18, -6;
                                         30,  30, -18];
      case 9
        oldTransformerPhaseShifts    = [-6,  -6,   18;
                                        -18, -18,  30;
                                         6,   6,   6;
                                         30,  30, -18;
                                         18,  18, -6];
      case 10
        oldTransformerPhaseShifts    = [ 0.01,   0.01,  -12;
                                         12,  12, -24;
                                         24,  24,  24;
                                        -24, -24,  12;
                                        -12, -12,  0.01];
      case 11
        oldTransformerPhaseShifts    = [ 12,  12,     -0.01;
                                         24,  24,     -12;
                                        -24, -24,     -24;
                                        -12, -12,      24;
                                        -0.01, -0.01,  12];
      case 12
        oldTransformerPhaseShifts    = [ -8,  -12,   -16;
                                         -20, -24,   -28;
                                          4,   0.01, -4;
                                          28,  24,    20;
                                          16,  12,    9];
%         oldTransformerPhaseShifts    = [ -8,  -12,   -16;
%                                          -20, -24,   -28;
%                                           4,   0.01, -4;
%                                           28,  24,    20;
%                                           16,  12,    9];
    
    end

    transformerPhaseShifts = zeros(size(oldTransformerPhaseShifts));

    if useRealVals == true
      transformerPhaseShifts = oldTransformerPhaseShifts;
    else
      for i = 1 : 5
        for j = 1 : 3
          transformerPhaseShifts(i, j) = oldTransformerPhaseShifts(i, j) + plusOrMinus * 24.25;
        end
        % transformerPhaseShifts(i, 3) = oldTransformerPhaseShifts(i, j) - plusOrMinus * 24.25;
      end
    end
%     transformerPhaseShifts        = [-23.99,  -23.99,  -24;
%                                       24.24,   24.28,   24.23;
%                                       11.86,   11.89,   11.85;
%                                       0.13,    0.15,    0.13;
%                                      -12.26,  -12.24,  -12.26];
  case 8
    switch pickWhich
      case 1
        transformerPhaseShifts        = [ 24.79,   24.79,   24.79;
                                      17.99,   17.99,   17.99;
                                      12.22,   12.22,   12.22;
                                      3.00,    3.00,    3.00;
                                     -3.00,   -3.00,   -3.00;
                                     -12.22,  -12.22,  -12.22;
                                     -17.99,  -17.99,  -17.99;
                                     -24.79,  -24.79,  -24.79];
      case 2
        transformerPhaseShifts    = [ -3.75,  -3.75,  -3.75;
                                         -11.25, -11.25, -11.25;
                                         -18.75, -18.75, -18.75;
                                         -26.25, -26.25, -26.25;
                                          26.25,  26.25,  26.25;
                                          18.75,  18.75, 18.75;
                                          11.25,  11.25, 11.25
                                          3.75,   3.75,  3.75];
    end
end
end

