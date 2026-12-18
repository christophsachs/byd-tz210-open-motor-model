function R = BYD_TZ210_run_validation(outfile)
%BYD_TZ210_RUN_VALIDATION  Four operating points, 40 ms each, compared with the PLECS model.
%   R = BYD_TZ210_run_validation              -> writes validation_<date_time>.csv
%   R = BYD_TZ210_run_validation('my.csv')    -> writes my.csv (never overwrites)
%   - runtime: a few seconds per point
%   - metrics over the last whole electrical periods (at least 3, about 12 ms)
%   - same metrics as the PLECS validation (2_PLECS_model/validation_V2.csv)

here = fileparts(mfilename('fullpath'));
if nargin < 1, outfile = sprintf('validation_%s.csv', datestr(now, 'yyyymmdd_HHMMSS')); end
if isempty(fileparts(outfile)), outfile = fullfile(here, outfile); end
assert(~isfile(outfile), 'exists: %s', outfile);

mdl = 'BYD_TZ210_2L_inverter_V1';
if verLessThan('matlab', '23.2'), mdl = [mdl '_R2018b']; end   % MATLAB before R2023b: exported copy
load_system(fullfile(here, [mdl '.slx']));
evalin('base', sprintf('run(''%s'');', fullfile(here, 'BYD_TZ210_parameters.m')));
p = evalin('base', 'p'); Vdc = evalin('base', 'Vdc'); Rs = evalin('base', 'Rs');
if Vdc ~= 945 || evalin('base', 'fsw') ~= 20e3
    warning('PLECS reference values hold for Vdc = 945 V, fsw = 20 kHz only');
end

% PLECS results (validation_V2.csv, same circuit as V3):
%     n_rpm  T_ref_Nm  T_mean_Nm  I1_peak_A  V1_peak_V  m_svpwm  idc_mean_A
ref = [ 5000   493.5     493.14     862.8      261.3     0.479    292.0
       14000   395.8     395.69     860.6      524.0     0.960    631.5
       30000   167.2     166.82     777.3      523.0     0.959    569.0
        8372    16.0      15.95      53.9      248.2     0.455     14.9];

tstop = 0.04; dt = 2e-6;
rows = {};
for k = 1:size(ref, 1)
    n = ref(k, 1); T = ref(k, 2);
    in = Simulink.SimulationInput(mdl);
    in = in.setVariable('n_rpm', n);
    in = in.setVariable('T_ref_Nm', T);
    in = in.setModelParameter('StopTime', num2str(tstop), 'OutputOption', 'SpecifiedOutputTimes', ...
        'OutputTimes', sprintf('0:%g:%g', dt, tstop));
    t0 = tic; out = sim(in);
    y = out.yout; t = (0:dt:tstop)';
    g = @(j) onGrid(y{j}.Values, t);                 % discrete outputs: held value
    iabc = g(1); idq = g(2); vdq = g(4); Te = g(5); idc = g(6); m = g(7); Tlim = g(8);

    % window: last whole electrical periods
    fe = p*n/60; nper = max(3, floor(0.012*fe));
    w = t >= t(end) - nper/fe - 1e-12; tt = t(w); Tw = tt(end) - tt(1);
    avg = @(x) trapz(tt, x(w, :))/Tw;
    fund = @(x) abs(2*trapz(tt, x(w).*exp(-1i*2*pi*fe*tt))/Tw);

    I1 = mean([fund(iabc(:, 1)), fund(iabc(:, 2)), fund(iabc(:, 3))]);
    i_m = avg(idq); v_m = avg(vdq); V1 = hypot(v_m(1), v_m(2));
    Tm = avg(Te); Tl = avg(Tlim);
    Pdc = Vdc*avg(idc); Psh = Tm*2*pi*n/60; Pcu = 1.5*Rs*avg(sum(idq.^2, 2));
    msv = V1/(Vdc/sqrt(3));
    dpc = @(a, b) 100*(a - b)/b;
    rows(end + 1, :) = {n, T, Tl, Tm, I1, i_m(1), i_m(2), V1, msv, max(m(w)), avg(idc), ...
        Pdc/1e3, Psh/1e3, Pcu/1e3, (Pdc - Psh - Pcu)/1e3, nper, ...
        ref(k, 3), dpc(Tm, ref(k, 3)), ref(k, 4), dpc(I1, ref(k, 4)), ref(k, 5), dpc(V1, ref(k, 5)), ...
        ref(k, 6), ref(k, 7), dpc(avg(idc), ref(k, 7))}; %#ok<AGROW>
    fprintf('[%s] point %d/%d  %5d rpm  %6.1f Nm  T = %7.2f Nm (PLECS %7.2f)  I1 = %6.1f A (PLECS %6.1f)  %4.0f s\n', ...
        datestr(now, 'HH:MM:SS'), k, size(ref, 1), n, T, Tm, ref(k, 3), I1, ref(k, 4), toc(t0));
end

names = {'n_rpm', 'T_ref_Nm', 'T_limit_Nm', 'T_mean_Nm', 'I1_peak_A', 'id_A', 'iq_A', 'V1_peak_V', 'm_svpwm', ...
    'm_max_inst', 'idc_mean_A', 'Pdc_kW', 'Pshaft_kW', 'Pcopper_kW', 'P_residual_kW', 'window_periods', ...
    'PLECS_T_mean_Nm', 'dT_pct', 'PLECS_I1_peak_A', 'dI1_pct', 'PLECS_V1_peak_V', 'dV1_pct', ...
    'PLECS_m_svpwm', 'PLECS_idc_mean_A', 'didc_pct'};
R = cell2table(rows, 'VariableNames', names);
writetable(R, outfile);
disp(R(:, {'n_rpm', 'T_ref_Nm', 'T_mean_Nm', 'dT_pct', 'I1_peak_A', 'dI1_pct', 'V1_peak_V', 'dV1_pct', ...
    'm_svpwm', 'PLECS_m_svpwm', 'idc_mean_A', 'didc_pct'}));
fprintf('written %s\n', outfile);
end

function x = onGrid(ts, t)
[tu, iu] = unique(ts.Time, 'last');
d = reshape(ts.Data, numel(ts.Time), []);
if numel(tu) == 1, x = repmat(d(iu, :), numel(t), 1); return; end   % constant signal
x = interp1(tu, d(iu, :), t, 'previous', 'extrap');
end
