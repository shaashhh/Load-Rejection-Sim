function gt_app()
%GT_APP  Interactive Transient Gas Turbine Load Rejection Simulator (MATLAB R2020b or newer).
%   Live controls re-run the thermodynamic model when a slider is released.
%   The "Cycle snapshot time" slider scrubs through the stored transient and
%   redraws the T-s and P-v diagrams without re-running the solver.
%
%   Files needed on the path: gt_*.m and gt_props.mat (CoolProp property tables).

D = load(fullfile(fileparts(mfilename('fullpath')), 'gt_props.mat'), 'fuelNames');
fuelNames = cellfun(@(c) strtrim(char(c)), cellstr(D.fuelNames), 'UniformOutput', false);
P0 = gt_params();
R  = [];

% ------------------------------------------------------------------ layout
fig = uifigure('Name', 'Transient Gas Turbine Load Rejection Simulator', ...
               'Position', [40 40 1440 860]);
g = uigridlayout(fig, [2 2]);
g.ColumnWidth = {340, '1x'}; g.RowHeight = {96, '1x'};

% control panel
cp = uipanel(g, 'Title', 'Operating conditions and controls', 'FontWeight', 'bold');
cp.Layout.Row = [1 2]; cp.Layout.Column = 1;
cg = uigridlayout(cp, [24 1]); cg.RowSpacing = 2;
cg.RowHeight = repmat({'fit'}, 1, 24);

uilabel(cg, 'Text', 'Fuel', 'FontWeight', 'bold');
ddFuel = uidropdown(cg, 'Items', fuelNames, 'Value', fuelNames{P0.fuel}, ...
                    'ValueChangedFcn', @(~,~) changed());

S = struct();
S.T1   = addSlider('Ambient temperature (degC)',          0,   45,  P0.T1-273.15, '%.0f degC');
S.load = addSlider('Initial electrical load (% of rated)', 20, 100, 100*P0.load_frac, '%.0f %%');
S.rej  = addSlider('Load rejected (% of initial load)',   10, 100, 100*P0.rej_frac, '%.0f %%');
S.H    = addSlider('Inertia constant H (s)',               2,  10,  P0.H, '%.1f s');
S.dr   = addSlider('Governor droop (%)',                   2,   8,  100*P0.droop, '%.1f %%');
S.rate = addSlider('Fuel valve closing rate (pu/s)',     0.25, 12,  P0.rate_dn, '%.2f pu/s');
S.wmin = addSlider('Minimum fuel limit (pu)',            0.08, 0.30, P0.Wmin, '%.3f pu');
S.trip = addSlider('Overspeed trip setting (%)',         105, 115,  100*P0.Ntrip, '%.1f %%');

cbReset = uicheckbox(cg, 'Text', 'Reset load reference to no-load on breaker opening', ...
                     'Value', P0.reset_ref, 'ValueChangedFcn', @(~,~) changed());
cbAuto  = uicheckbox(cg, 'Text', 'Re-run automatically when a control changes', 'Value', true);
bg = uigridlayout(cg, [1 3]); bg.Padding = [0 0 0 0];
uibutton(bg, 'Text', 'Run', 'FontWeight', 'bold', 'ButtonPushedFcn', @(~,~) runModel());
uibutton(bg, 'Text', 'Defaults', 'ButtonPushedFcn', @(~,~) setDefaults());
uibutton(bg, 'Text', 'Export', 'ButtonPushedFcn', @(~,~) exportResults());
uilabel(cg, 'Text', 'Cycle snapshot time after breaker opening (s)', 'FontWeight', 'bold');
snapSl = uislider(cg, 'Limits', [0 P0.tend-P0.t0], 'Value', 0.5, ...
                  'ValueChangedFcn', @(~,~) drawCycle(), 'ValueChangingFcn', @(~,e) drawCycle(e.Value));
lblStatus = uilabel(cg, 'Text', 'Ready.', 'WordWrap', 'on', 'FontColor', [0.3 0.3 0.3]);

% KPI tiles
kp = uigridlayout(g, [2 4]); kp.Layout.Row = 1; kp.Layout.Column = 2;
kp.RowHeight = {'1x','1x'}; kp.RowSpacing = 4; kp.ColumnSpacing = 6;
K.peak   = tile('Peak speed');        K.tpk  = tile('Time to peak');
K.status = tile('Status');            K.phi  = tile('Min primary-zone phi / LBO');
K.load   = tile('Load before rejection'); K.eta = tile('Thermal / exergy efficiency');
K.SM     = tile('Min surge margin');  K.Tex  = tile('Exhaust temp. before / after');

% plot tabs
tg = uitabgroup(g); tg.Layout.Row = 2; tg.Layout.Column = 2;
tabs = {'Speed and power', {'speed','power'};
        'Temperatures and fuel', {'temps','fuel'};
        'T-s and P-v diagrams', {'Ts','Pv'};
        'Compressor map and exergy', {'map','exergy'}};
AX = struct();
for k = 1:size(tabs,1)
    t = uitab(tg, 'Title', tabs{k,1});
    tgl = uigridlayout(t, [1 2]);
    for j = 1:2
        AX.(tabs{k,2}{j}) = uiaxes(tgl);
    end
end

runModel();

% ------------------------------------------------------------------ helpers
    function s = addSlider(label, lo, hi, val, fmt)
        h = uigridlayout(cg, [1 2]); h.Padding = [0 0 0 0]; h.ColumnWidth = {'1x', 80};
        uilabel(h, 'Text', label);
        s.lbl = uilabel(h, 'Text', sprintf(fmt, val), 'HorizontalAlignment', 'right', 'FontWeight', 'bold');
        s.sl = uislider(cg, 'Limits', [lo hi], 'Value', val, 'MajorTicksMode', 'auto');
        s.fmt = fmt;
        s.sl.ValueChangingFcn = @(~,e) set(s.lbl, 'Text', sprintf(fmt, e.Value));
        s.sl.ValueChangedFcn  = @(src,~) sliderDone(s.lbl, fmt, src.Value);
    end

    function sliderDone(lbl, fmt, v)
        lbl.Text = sprintf(fmt, v);
        changed();
    end

    function h = tile(title)
        p = uipanel(kp, 'Title', title, 'FontSize', 11);
        gl = uigridlayout(p, [1 1]); gl.Padding = [6 0 6 0];
        h = uilabel(gl, 'Text', '-', 'FontSize', 17, 'FontWeight', 'bold');
    end

    function changed()
        if cbAuto.Value, runModel(); end
    end

    function par = readControls()
        par = gt_params();
        par.fuel      = find(strcmp(fuelNames, ddFuel.Value), 1);
        par.T1        = 273.15 + S.T1.sl.Value;
        par.load_frac = S.load.sl.Value/100;
        par.rej_frac  = S.rej.sl.Value/100;
        par.H         = S.H.sl.Value;
        par.droop     = S.dr.sl.Value/100;
        par.rate_dn   = S.rate.sl.Value;
        par.Wmin      = S.wmin.sl.Value;
        par.Ntrip     = S.trip.sl.Value/100;
        par.reset_ref = cbReset.Value;
    end

    function runModel()
        lblStatus.Text = 'Solving...'; lblStatus.FontColor = [0.2 0.2 0.6]; drawnow;
        try
            tic; R = gt_simulate(readControls()); el = toc;
        catch err
            lblStatus.Text = ['Solver error: ' err.message]; lblStatus.FontColor = [0.8 0 0];
            return
        end
        views = {'speed','power','temps','fuel','map','exergy'};
        for v = 1:numel(views), gt_plot(AX.(views{v}), R, views{v}); end
        drawCycle();
        kk = R.kpi; ts = R.ts; i0 = R.snap.i0;
        K.peak.Text = sprintf('%.2f %%  (%.0f rpm)', 100*kk.N_peak, 60*R.par.f_grid*kk.N_peak);
        K.tpk.Text  = sprintf('%.2f s', kk.t_peak);
        if kk.tripped
            K.status.Text = 'OVERSPEED TRIP'; K.status.FontColor = [0.8 0 0];
        elseif kk.flameout
            K.status.Text = 'FLAME-OUT'; K.status.FontColor = [0.85 0.4 0];
        else
            K.status.Text = sprintf('Held - settles %.1f s', kk.t_settle); K.status.FontColor = [0 0.5 0];
        end
        K.phi.Text  = sprintf('%.3f / %.2f', kk.phi_min, R.Pr.phiLBO);
        if kk.load_limited
            K.load.Text = sprintf('%.1f MW (TIT-limited)', kk.load0_MW);
        else
            K.load.Text = sprintf('%.1f MW', kk.load0_MW);
        end
        K.eta.Text  = sprintf('%.1f %% / %.1f %%', 100*ts.eta_th(i0), 100*ts.eta_II(i0));
        K.SM.Text   = sprintf('%.1f %%', 100*kk.SM_min);
        K.Tex.Text  = sprintf('%.0f K / %.0f K', ts.T4(i0), ts.T4(end));
        lblStatus.Text = sprintf('Solved in %.1f s (%d time steps).', el, numel(ts.t));
        lblStatus.FontColor = [0.3 0.3 0.3];
    end

    function drawCycle(tval)
        if isempty(R), return; end
        if nargin < 1, tval = snapSl.Value; end
        gt_plot(AX.Ts, R, 'Ts', tval);
        gt_plot(AX.Pv, R, 'Pv', tval);
    end

    function setDefaults()
        f = fieldnames(S);
        vals = [P0.T1-273.15, 100*P0.load_frac, 100*P0.rej_frac, P0.H, 100*P0.droop, ...
                P0.rate_dn, P0.Wmin, 100*P0.Ntrip];
        for i = 1:numel(f)
            S.(f{i}).sl.Value = vals(i);
            S.(f{i}).lbl.Text = sprintf(S.(f{i}).fmt, vals(i));
        end
        ddFuel.Value = fuelNames{P0.fuel}; cbReset.Value = P0.reset_ref;
        runModel();
    end

    function exportResults()
        if isempty(R), return; end
        stamp = datestr(now, 'yyyymmdd_HHMMSS');
        res = R; res.ts = rmfield(res.ts, 'X'); %#ok<NASGU>
        save(['gt_result_' stamp '.mat'], 'res');
        f = fieldnames(AX);
        for i = 1:numel(f)
            exportgraphics(AX.(f{i}), sprintf('gt_%s_%s.png', f{i}, stamp), 'Resolution', 300);
        end
        lblStatus.Text = ['Exported results and 300 dpi plots with tag ' stamp];
    end
end
