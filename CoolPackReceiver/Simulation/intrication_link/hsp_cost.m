function C = hsp_cost(P)
%HSP_COST  Work of the equaliser on the STM32U3B5, for one radio frame (1 ms).
% Based on cycle counts published by ST in application note AN6400, table 8:
%   matrix product 32x32 by 32x32 : 19062 cycles -> 0.58 cycle per multiplication
%   matrix inverse 10x10          :  8661 cycles -> scaled with the cube of the size
% It is an estimate: short matrices are less efficient, and nothing was measured on a board.
perMult = 19062/32^3;  budget = 96e6*P.Tframe;              % cycles available in one frame
nc = 4*(2*P.eqSide+1);  nK = numel(P.iKnown);
learn = @(rows) nc*nc*rows + nc*4*rows + nc*nc*4;           % A'A, A'D, then weights
apply = P.nData*nc*4;                                       % rebuild the data symbols
C.solve = 8661*(nc/10)^3/budget;                            % one inverse on the HSP
C.pass1 = (learn(nK) + apply)*perMult/budget;
C.pass2 = (learn(P.nPairs) + apply)*perMult/budget;         % extra work of the second pass
C.total = C.pass1 + C.solve + (P.eqPasses == 2)*(C.pass2 + C.solve);
fprintf('  window %d symbols, %d weights per output:\n', 2*(2*P.eqSide+1), nc);
fprintf('    pass 1: products %4.1f %% + inverse %4.1f %% of the HSP\n', 100*C.pass1, 100*C.solve);
if P.eqPasses == 2, fprintf('    pass 2: products %4.1f %% + inverse %4.1f %% of the HSP\n', 100*C.pass2, 100*C.solve); end
fprintf('    total  %4.1f %% of the HSP, that is %.2f ms added to the latency\n', 100*C.total, 1e3*C.total*P.Tframe);
end
