%% BYD TZ210 reconstruction: parameters of the Simulink model (V1)
% - runs on model load and before every simulation (callbacks)
% - same values as the PLECS model V3

%% ===================== USER PARAMETERS (edit here) =====================
n_rpm    = 5000;      % speed [rpm], 500 ... 30511, imposed
T_ref_Nm = 493;       % torque reference [Nm], clipped to Tmax(n), < 0 = generating
Vdc      = 945;       % DC-link voltage [V], nameplate
fsw      = 20e3;      % switching = carrier = sampling frequency [Hz], assumed
Ron      = 1e-3;      % MOSFET on-resistance [Ohm]
Cdc      = 1e-3;      % DC-link capacitance [F]
Rdc      = 1e-3;      % DC source resistance [Ohm]
Rs       = 0.01456;   % phase resistance [Ohm], DC, 120 C (10.45 mOhm at 20 C)
%% ========================= END OF USER PARAMETERS ======================

%% Machine and limits (fixed)
p    = 3;             % pole pairs
Ipk  = 865.2;         % current limit [A peak]
Vmax = 523.1;         % fundamental phase voltage limit [V peak]
Lls  = 1e-7;          % leakage inductance [H], negligible (as in PLECS)
Ts   = 1/fsw;         % controller sample time [s], carrier valley

%% Tables (whole machine, amplitude-invariant dq, magnets 100 C)
tbl_file  = fullfile(fileparts(mfilename('fullpath')), 'BYD_TZ210_tables_V2.mat');
D         = load(tbl_file);
Mot.mag_t = D.mag_t;  % psi_d, psi_q and incremental L over (i_d, i_q)
Ref       = D.ref;    % Tmax(n), optimal i_d*, i_q* over (n, u = |T|/Tmax)
nmin = Ref.n_rpm(1);  nmax = Ref.n_rpm(end);

%% Current controller gains
[IQg, IDg] = meshgrid(Mot.mag_t.imq, Mot.mag_t.imd);
inCircle   = (IDg.^2 + IQg.^2) <= Ipk^2;
Ld_min = min(Mot.mag_t.Lmidd(inCircle));   % smallest incremental L inside the current circle
Lq_min = min(Mot.mag_t.Lmiqq(inCircle));
fc  = fsw/20;                % current-loop bandwidth [Hz]
wc  = 2*pi*fc;
Kpd = wc*Ld_min;  Kpq = wc*Lq_min;          % P gains [V/A]
Ti  = 4/wc;                                 % integral time [s]
Kid = Kpd/Ti;     Kiq = Kpq/Ti;             % I gains [V/(A s)]
vlim = 1.0;                  % voltage limit, fraction of Vdc/sqrt(3)
clear D IQg IDg inCircle tbl_file
