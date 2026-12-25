function P = params(mode, K, nTx)
%PARAMS  All the design values of the Intrication radio link, in one place.
%   P = params('QPSK', 5, 2)    default mode, short code, two emitter antennas
%   P = params('16QAM', 7, 1)   high-quality mode, long code, one antenna (for comparison)
% Decided for the product: K = 5, two emitter antennas, equaliser on the pod's HSP.
% Values marked [study] come from Development_Docs/Intrication/radio_study.md
% (25 December 2026). Values marked [assumed] are to be measured.
if nargin < 1, mode = 'QPSK'; end
if nargin < 2, K = 5; end
if nargin < 3, nTx = 2; end
P.mode = mode;  P.K = K;  P.nTx = nTx;

% --- Signal ---------------------------------------------------------------
P.Rs      = 0.55e6;      % symbols per second, one sub-carrier       [study]
P.rolloff = 0.2;         % root-raised-cosine roll-off               [study]
P.spacing = 0.66e6;      % distance between sub-carriers, Hz         [study]
P.Tframe  = 1e-3;        % radio frame, s                 [step 7 analysis]
P.nSym    = round(P.Rs*P.Tframe);   % 550 symbols per frame

% --- Frame, counted in PAIRS of symbols (Alamouti works on pairs) ---------
P.nPairs = P.nSym/2;     % 275 pairs
P.nPre   = 20;           % known pairs at the start (preamble)     [assumed]
P.nPil   = 21;           % known pairs spread in the data (pilots) [assumed]
P.nData  = P.nPairs - P.nPre - P.nPil;                 % 234 pairs = 468 symbols
P.iPre   = (1:P.nPre)';
P.iPil   = P.nPre + round((1:P.nPil)'*(P.nPairs-P.nPre)/(P.nPil+1));
P.iKnown = [P.iPre; P.iPil];
P.iData  = setdiff((1:P.nPairs)', P.iKnown);

% --- Modulation and error-correcting code ----------------------------------
% punct: first row = bits kept from generator 1, second row = generator 2.
% Patterns found by an exhaustive search (puncture_search.py): largest free distance,
% and not catastrophic. A catastrophic pattern turns a few radio errors into a ruined
% frame: the first search missed that, test 6 in test_model.m now checks it.
switch K
    case 5, P.gen = [1 0 0 1 1; 1 1 1 0 1];             % octal 23, 35
    case 7, P.gen = [1 0 1 1 0 1 1; 1 1 1 1 0 0 1];     % octal 133, 171
    otherwise, error('K must be 5 or 7');
end
switch mode
    case 'QPSK'                                          % rate 4/5  [study]
        P.bps = 2;  P.rate = 4/5;  P.audioBits = 672;
        if K == 5, P.punct = [0 1 0 1; 1 0 1 1]; else, P.punct = [1 1 1 1; 0 0 0 1]; end
    case '16QAM'                                         % rate 2/3  [study]
        P.bps = 4;  P.rate = 2/3;  P.audioBits = 1152;
        if K == 5, P.punct = [0 1; 1 1]; else, P.punct = [1 1; 0 1]; end
    otherwise, error('mode must be QPSK or 16QAM');
end
P.nCoded = 2*P.nData*P.bps;                              % coded bits per frame
P.nInfo  = floor(P.nCoded*P.rate/size(P.punct,2))*size(P.punct,2);  % incl. K-1 zeros
P.perm   = mod((0:P.nCoded-1)'*383, P.nCoded) + 1;       % interleaver (383 is prime)

% --- Link budget ------------------------------------------------------------
P.f_MHz     = 540;       % middle of 470-608 MHz                     [study]
P.erpTotal  = 50;        % mW ERP for the four sub-carriers together  [study]
P.NF        = 6;         % receiver noise figure, dB                [assumed]
P.speed     = 1.5;       % performer's walking speed, m/s           [assumed]

% --- Receiver imperfections --------------------------------------------------
P.evm       = 0.05;      % error of the whole analogue chain, rms    [study]
P.cfo       = 200;       % leftover frequency error, +/- Hz         [assumed]
P.timingErr = 0.03;      % leftover timing error, in symbols        [assumed]
P.imageDB   = -35;       % I/Q image                                 [study]
P.enob      = 10.9;      % useful bits of the ADC                    [study]
P.adcBackoff= 13;        % rms level below ADC full scale, dB        [study]
P.delayRms  = 100e-9;    % echo spread of the venue (rms), s        [assumed]
P.eqRidge   = 0.01;      % equaliser: strength of the noise protection [assumed]
P.eqPasses  = 1;         % equaliser: 1 = known symbols only; 2 does not fit in the HSP
P.eqSide    = 1;         % equaliser: neighbouring pairs used on each side (6 symbols in all)
P.paBackoff = 9;         % emitter amplifier: rms below saturation, dB [assumed]
end
