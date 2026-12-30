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
%
% Ein vollständiger Scan besteht aus:
%
% Start -> Max -> Min -> Start -> Min -> Max -> Start
%
% Deshalb wird erst jede ZWEITE Rückkehr zum Startpotential
% als Grenze eines neuen Scans verwendet.
% ------------------------------------------------------------

E_start = E_we(1);

% Toleranz für die Rückkehr zum Startpotential
tol = 0.005;

% Punkte finden, die ungefähr dem Startpotential entsprechen
idx_startPotential = find(abs(E_we - E_start) < tol);

% Mindestabstand zwischen zwei Rückkehrpunkten
minDistance = 500;

% Mehrfachpunkte um das Startpotential zu einem Punkt zusammenfassen
rueckkehrpunkte = idx_startPotential( ...
    [true; diff(idx_startPotential) > minDistance]);

% Sicherstellen, dass der erste Punkt enthalten ist
if rueckkehrpunkte(1) ~= 1
    rueckkehrpunkte = [1; rueckkehrpunkte];
end

% Nur jeden zweiten Rückkehrpunkt verwenden
% 1 = Start
% 3 = Ende Scan 1
% 5 = Ende Scan 2
% usw.
scanGrenzen = rueckkehrpunkte(1:2:end);

% Sicherstellen, dass der letzte Datenpunkt enthalten ist
if scanGrenzen(end) < length(E_we)
    
    % Falls der letzte Scan vollständig ist, sollte der letzte
    % Rückkehrpunkt verwendet werden
    if abs(E_we(end) - E_start) < tol
        scanGrenzen(end+1) = length(E_we);
    else
        scanGrenzen(end+1) = length(E_we);
    end
    
end

% Anzahl der vollständigen Scans
nScans = length(scanGrenzen) - 1;

fprintf('Gefundene Rückkehrpunkte zum Startpotential:\n');
disp(rueckkehrpunkte);

fprintf('Verwendete Scan-Grenzen:\n');
disp(scanGrenzen);

fprintf('Anzahl vollständiger Scans: %d\n\n', nScans);

%% Farben

farben = nebula(nScans);


%% Speicher für Peakdaten

PeakData = struct();


%% ------------------------------------------------------------
%  ABBILDUNG ERSTELLEN
%  ------------------------------------------------------------

figure(1);
clf;
hold on;

set(groot, 'DefaultTextInterpreter', 'latex');
set(groot, 'DefaultAxesTickLabelInterpreter', 'latex');
set(groot, 'DefaultLegendInterpreter', 'latex');



%% ------------------------------------------------------------
%  JEDEN SCAN AUSWERTEN
%  ------------------------------------------------------------

for scan = 1:nScans

    %% Grenzen des jeweiligen vollständigen CV-Scans
    
    startIndex = scanGrenzen(scan);
    endIndex   = scanGrenzen(scan + 1);
    
    % Daten des einzelnen CV-Scans
    E_scan = E_we(startIndex:endIndex);
    I_scan = I(startIndex:endIndex);
    
    
    %% --------------------------------------------------------
    % Positive Potentiale
    % --------------------------------------------------------
    
    idx_pos = find(E_scan > 0);
    
    E_pos = E_scan(idx_pos);
    I_pos = I_scan(idx_pos);
    
    
    % Maximum bei positiven Potentialen
    [I_max_pos, idx_max_pos_local] = max(I_pos);
    
    idx_max_pos = idx_pos(idx_max_pos_local);
    E_max_pos = E_scan(idx_max_pos);
    
    
    % Minimum bei positiven Potentialen
    [I_min_pos, idx_min_pos_local] = min(I_pos);
    
    idx_min_pos = idx_pos(idx_min_pos_local);
    E_min_pos = E_scan(idx_min_pos);
    
    
    %% --------------------------------------------------------
    % Negative Potentiale
    % --------------------------------------------------------
    
    idx_neg = find(E_scan < 0);
    
    E_neg = E_scan(idx_neg);
    I_neg = I_scan(idx_neg);
    
    
    % Maximum bei negativen Potentialen
    [I_max_neg, idx_max_neg_local] = max(I_neg);
    
    idx_max_neg = idx_neg(idx_max_neg_local);
    E_max_neg = E_scan(idx_max_neg);
    
    
    % Minimum bei negativen Potentialen
    [I_min_neg, idx_min_neg_local] = min(I_neg);
    
    idx_min_neg = idx_neg(idx_min_neg_local);
    E_min_neg = E_scan(idx_min_neg);
    
    
    %% --------------------------------------------------------
    % Peak-to-Peak Abstände
    % --------------------------------------------------------
    
    % Positive Seite
    DeltaE_pos = abs(E_max_pos - E_min_pos);
    E_half_pos = (E_max_pos + E_min_pos)/2;
    
    
    % Negative Seite
    DeltaE_neg = abs(E_max_neg - E_min_neg);
    E_half_neg = (E_max_neg + E_min_neg)/2;
    
    
    %% --------------------------------------------------------
    % Ergebnisse speichern
    % --------------------------------------------------------
    
    PeakData(scan).E_max_pos = E_max_pos;
    PeakData(scan).I_max_pos = I_max_pos;
    
    PeakData(scan).E_min_pos = E_min_pos;
    PeakData(scan).I_min_pos = I_min_pos;
    
    PeakData(scan).E_max_neg = E_max_neg;
    PeakData(scan).I_max_neg = I_max_neg;
    
    PeakData(scan).E_min_neg = E_min_neg;
    PeakData(scan).I_min_neg = I_min_neg;
    
    PeakData(scan).DeltaE_pos = DeltaE_pos;
    PeakData(scan).E_half_pos = E_half_pos;
    
    PeakData(scan).DeltaE_neg = DeltaE_neg;
    PeakData(scan).E_half_neg = E_half_neg;
    
    
    %% --------------------------------------------------------
    % Scan plotten
    % --------------------------------------------------------
    
    plot(E_scan, I_scan, ...
        'Color', farben(scan,:), ...
        'LineWidth', 1.1, ...
        'DisplayName', sprintf('Scan %d', scan));
    
    
    % %% Peaks markieren
    % 
    % % Positive Peaks
    % plot(E_max_pos, I_max_pos, 'o', ...
    %     'MarkerSize', 7, ...
    %     'MarkerFaceColor', farben(scan,:), ...
    %     'MarkerEdgeColor', 'k', ...
    %     'HandleVisibility', 'off');
    % 
    % plot(E_min_pos, I_min_pos, 's', ...
    %     'MarkerSize', 7, ...
    %     'MarkerFaceColor', farben(scan,:), ...
    %     'MarkerEdgeColor', 'k', ...
    %     'HandleVisibility', 'off');
    % 
    % 
    % % Negative Peaks
    % plot(E_max_neg, I_max_neg, 'o', ...
    %     'MarkerSize', 7, ...
    %     'MarkerFaceColor', farben(scan,:), ...
    %     'MarkerEdgeColor', 'k', ...
    %     'HandleVisibility', 'off');
    % 
    % plot(E_min_neg, I_min_neg, 's', ...
    %     'MarkerSize', 7, ...
    %     'MarkerFaceColor', farben(scan,:), ...
    %     'MarkerEdgeColor', 'k', ...
    %     'HandleVisibility', 'off');
    % 
    % 
    %% Ergebnisse ausgeben
    
    fprintf('========================================\n');
    fprintf('SCAN %d\n', scan);
    fprintf('========================================\n');
    
    fprintf('\nPositive Potentiale:\n');
    fprintf('Maximum: E = %.4f V, I = %.4e A\n', ...
        E_max_pos, I_max_pos);
    
    fprintf('Minimum: E = %.4f V, I = %.4e A\n', ...
        E_min_pos, I_min_pos);
    
    fprintf('Delta E = %.4f V\n', DeltaE_pos);
    fprintf('E_1/2   = %.4f V\n', E_half_pos);
    
    
    fprintf('\nNegative Potentiale:\n');
    fprintf('Maximum: E = %.4f V, I = %.4e A\n', ...
        E_max_neg, I_max_neg);
    
    fprintf('Minimum: E = %.4f V, I = %.4e A\n', ...
        E_min_neg, I_min_neg);
    
    fprintf('Delta E = %.4f V\n', DeltaE_neg);
    fprintf('E_1/2   = %.4f V\n\n', E_half_neg);

end


%% ------------------------------------------------------------
%  FORMATIERUNG DES PLOTS
%  ------------------------------------------------------------

xlabel('Spannung / V vs. Fc/$\mathrm{Fc^+}$');
ylabel('Stromst{\"a}rke / A');

legend('Location', 'southeast');
legend boxoff;

ax = gca;

xlim([-2.87688 1.72407]);

ax.FontSize = 11;

box on;

pbaspect([3 2 1]);

hold off;


set(gcf,'Units', 'centimeter','Position',[0 0 15 10]);
exportgraphics(gcf, 'CV_Vacac2Bipy_fullscann_100mVs_5scans.pdf');
% saveas(gcf, 'UVVis_inactive_THF', 'svg');
% saveas(gcf, 'UVVis_inactive_DCM_THF', 'png');
