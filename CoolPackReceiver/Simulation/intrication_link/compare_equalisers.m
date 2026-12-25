% COMPARE_EQUALISERS  Which equaliser is worth its place in the HSP? (about 5 minutes)
% One or two passes, windows of 6, 10 or 14 symbols ("side" = 1, 2, 3).
% Result in compare_equalisers_trace.txt
rand('twister',1); randn('twister',2);
on=cell2struct(num2cell(ones(1,6)),{'pa','echoes','image','adc','timing','cfo'},2);
md={'QPSK','16QAM'}; nd=[8.9 14.4]; one=[7.9 13.4];
cfg=[1 1; 2 1; 1 2; 2 2; 2 3];
for m=1:2, for tau=[0 100 200 400 1000]
  P=params(md{m},5,2); P.delayRms=tau*1e-9; o=on; s=nd(m)+10; if tau==0, o.echoes=0; s=one(m); end
  printf('%s %4d ns at %.1f dB:',md{m},tau,s);
  for c=1:size(cfg,1), P.eqPasses=cfg(c,1); P.eqSide=cfg(c,2);
    rand('twister',5); randn('twister',6); f=0;q=0; for j=1:4, W=sim_waveform(P,s,250,o); f=f+W.fer/4; q=q+W.ferEq/4; end
    if c==1, printf(' none %.2f%% |',100*f); end
    printf(' %dpass/side%d %.2f%%',cfg(c,1),cfg(c,2),100*q);
  end, printf('\n'); fflush(stdout);
end, end

for s = 1:2, for p = 1:2, P = params(); P.eqSide = s; P.eqPasses = p; printf('%d pass(es)\n', p); hsp_cost(P); end, end
