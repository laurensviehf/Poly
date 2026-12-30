close all;
clear variables;
clc;

%% Daten einlesen

data = readtable('02_VacacBipy_100mVs_m2p2to2V_4scans_C01.txt');

E_we = data{:,1};
I    = data{:,2};

cut = 6;

E_we = E_we(1:end-cut);
I    = I(1:end-cut);

% Referenzkorrektur
E_we = E_we - 0.4760;


%% ------------------------------------------------------------
% SCANS AUTOMATISCH TRENNEN
% ------------------------------------------------------------

E_start = E_we(1);

tol = 0.005;
idx_startPotential = find(abs(E_we - E_start) < tol);

minDistance = 500;

rueckkehrpunkte = idx_startPotential( ...
    [true; diff(idx_startPotential) > minDistance]);

if rueckkehrpunkte(1) ~= 1
    rueckkehrpunkte = [1; rueckkehrpunkte];
end

scanGrenzen = rueckkehrpunkte(1:2:end);

if scanGrenzen(end) < length(E_we)
    scanGrenzen(end+1) = length(E_we);
end

nScans = length(scanGrenzen) - 1;

fprintf('Gefundene Rueckkehrpunkte zum Startpotential:\n');
disp(rueckkehrpunkte);

fprintf('Verwendete Scan-Grenzen:\n');
disp(scanGrenzen);

fprintf('Anzahl vollstaendiger Scans: %d\n\n', nScans);


%% Farben

farben = nebula(nScans);


%% ------------------------------------------------------------
% SIGNALBEREICHE MANUELL DEFINIEREN
%
% type:
%   'max'  -> nur lokales Maximum im Bereich suchen
%   'min'  -> nur lokales Minimum im Bereich suchen
%   'both' -> Maximum und Minimum im Bereich suchen
%
% label:
%   Name des Signals fuer Ausgabe / Speicherung
% ------------------------------------------------------------

signalDefs = struct([]);

% Beispiel fuer zwei Oxidationssignale bei positiven Potentialen
signalDefs(1).label = 'Ox1';
signalDefs(1).range = [0.60 1.05];
signalDefs(1).type  = 'max';

signalDefs(2).label = 'Ox2';
signalDefs(2).range = [1 1.3];
signalDefs(2).type  = 'max';

% Beispiel fuer zwei Reduktionssignale, die jeweils separat gepickt werden
signalDefs(3).label = 'Red1';
signalDefs(3).range = [-1.43 -1.08];
signalDefs(3).type  = 'both';

signalDefs(4).label = 'Red2';
signalDefs(4).range = [-2.164 -1.77];
signalDefs(4).type  = 'both';

nSignals = numel(signalDefs);


%% Speicher fuer Peakdaten

PeakData = struct();


%% ------------------------------------------------------------
% ABBILDUNG ERSTELLEN
% ------------------------------------------------------------

figure(1);
clf;
hold on;

set(groot, 'DefaultTextInterpreter', 'latex');
set(groot, 'DefaultAxesTickLabelInterpreter', 'latex');
set(groot, 'DefaultLegendInterpreter', 'latex');


%% ------------------------------------------------------------
% JEDEN SCAN AUSWERTEN
% ------------------------------------------------------------

for scan = 1:nScans

    startIndex = scanGrenzen(scan);
    endIndex   = scanGrenzen(scan + 1);

    E_scan = E_we(startIndex:endIndex);
    I_scan = I(startIndex:endIndex);

    % Gesamten Scan plotten
    plot(E_scan, I_scan, ...
        'Color', farben(scan,:), ...
        'LineWidth', 1.1, ...
        'DisplayName', sprintf('Scan %d', scan));

    fprintf('========================================\n');
    fprintf('SCAN %d\n', scan);
    fprintf('========================================\n');

    % Struktur fuer diesen Scan vorbereiten
    PeakData(scan).scan = scan;

    %% Alle manuell definierten Signale auswerten
    for s = 1:nSignals

        label = signalDefs(s).label;
        range = signalDefs(s).range;
        mode  = signalDefs(s).type;

        % Punkte innerhalb des Potentialbereichs
        idx_range = find(E_scan >= min(range) & E_scan <= max(range));

        if isempty(idx_range)
            fprintf('\n%s:\n', label);
            fprintf('  Keine Datenpunkte im Bereich [%.3f, %.3f] V\n', ...
                range(1), range(2));

            PeakData(scan).(label).range = range;
            PeakData(scan).(label).type  = mode;
            PeakData(scan).(label).E_max = NaN;
            PeakData(scan).(label).I_max = NaN;
            PeakData(scan).(label).E_min = NaN;
            PeakData(scan).(label).I_min = NaN;
            PeakData(scan).(label).DeltaE = NaN;
            PeakData(scan).(label).E_half = NaN;
            continue;
        end

        E_sub = E_scan(idx_range);
        I_sub = I_scan(idx_range);

        PeakData(scan).(label).range = range;
        PeakData(scan).(label).type  = mode;

        fprintf('\n%s:\n', label);
        fprintf('  Bereich: [%.3f, %.3f] V\n', range(1), range(2));

        switch lower(mode)

            case 'max'
                [I_max, idx_max_local] = max(I_sub);
                E_max = E_sub(idx_max_local);

                PeakData(scan).(label).E_max = E_max;
                PeakData(scan).(label).I_max = I_max;
                PeakData(scan).(label).E_min = NaN;
                PeakData(scan).(label).I_min = NaN;
                PeakData(scan).(label).DeltaE = NaN;
                PeakData(scan).(label).E_half = NaN;

                fprintf('  Maximum: E = %.4f V, I = %.4e A\n', E_max, I_max);

                % Peak markieren
                plot(E_max, I_max, 'o', ...
                    'MarkerSize', 7, ...
                    'MarkerFaceColor', farben(scan,:), ...
                    'MarkerEdgeColor', 'k', ...
                    'HandleVisibility', 'off');

            case 'min'
                [I_min, idx_min_local] = min(I_sub);
                E_min = E_sub(idx_min_local);

                PeakData(scan).(label).E_max = NaN;
                PeakData(scan).(label).I_max = NaN;
                PeakData(scan).(label).E_min = E_min;
                PeakData(scan).(label).I_min = I_min;
                PeakData(scan).(label).DeltaE = NaN;
                PeakData(scan).(label).E_half = NaN;

                fprintf('  Minimum: E = %.4f V, I = %.4e A\n', E_min, I_min);

                % Peak markieren
                plot(E_min, I_min, 's', ...
                    'MarkerSize', 7, ...
                    'MarkerFaceColor', farben(scan,:), ...
                    'MarkerEdgeColor', 'k', ...
                    'HandleVisibility', 'off');

            case 'both'
                [I_max, idx_max_local] = max(I_sub);
                E_max = E_sub(idx_max_local);

                [I_min, idx_min_local] = min(I_sub);
                E_min = E_sub(idx_min_local);

                DeltaE = abs(E_max - E_min);
                E_half = (E_max + E_min) / 2;

                PeakData(scan).(label).E_max = E_max;
                PeakData(scan).(label).I_max = I_max;
                PeakData(scan).(label).E_min = E_min;
                PeakData(scan).(label).I_min = I_min;
                PeakData(scan).(label).DeltaE = DeltaE;
                PeakData(scan).(label).E_half = E_half;

                fprintf('  Maximum: E = %.4f V, I = %.4e A\n', E_max, I_max);
                fprintf('  Minimum: E = %.4f V, I = %.4e A\n', E_min, I_min);
                fprintf('  Delta E = %.4f V\n', DeltaE);
                fprintf('  E_1/2   = %.4f V\n', E_half);

                % Peaks markieren
                plot(E_max, I_max, 'o', ...
                    'MarkerSize', 7, ...
                    'MarkerFaceColor', farben(scan,:), ...
                    'MarkerEdgeColor', 'k', ...
                    'HandleVisibility', 'off');

                plot(E_min, I_min, 's', ...
                    'MarkerSize', 7, ...
                    'MarkerFaceColor', farben(scan,:), ...
                    'MarkerEdgeColor', 'k', ...
                    'HandleVisibility', 'off');

            otherwise
                error('Unbekannter Typ "%s" fuer Signal "%s".', mode, label);
        end
    end

    fprintf('\n');
end


%% ------------------------------------------------------------
% FORMATIERUNG DES PLOTS
% ------------------------------------------------------------

xlabel('Potential / V vs. Fc/$\mathrm{Fc^+}$');
ylabel('Stromst{\"a}rke / A');

legend('Location', 'southeast');
legend boxoff;

ax = gca;
xlim([-2.87688 1.72407]);
ax.FontSize = 11;

box on;
pbaspect([3 2 1]);

hold off;

set(gcf, 'Units', 'centimeter', 'Position', [0 0 15 10]);

% exportgraphics(gcf, 'CV_Vacac3_fullscann_100mVs_3scans.pdf');
% saveas(gcf, 'UVVis_inactive_THF', 'svg');
% saveas(gcf, 'UVVis_inactive_DCM_THF', 'png');
