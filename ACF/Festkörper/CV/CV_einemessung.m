close all;
clear variables;

filename = 'A05_01MBaCl2_VSe2_02_CV_C02.mpt';

%% 1. Anzahl der Header-Zeilen automatisch auslesen
fid = fopen(filename, 'r');
if fid == -1
    error('Datei konnte nicht geöffnet werden: %s', filename);
end
fgetl(fid); % Erste Zeile überspringen ("EC-Lab ASCII FILE")
headerLineStr = fgetl(fid); % Zweite Zeile ("Nb header lines : 60")
fclose(fid);

% Zahl aus der zweiten Zeile extrahieren
nbHeaderLines = sscanf(headerLineStr, 'Nb header lines : %d');

%% 2. Daten einlesen (Tab-getrennt, mit übersprungenem Header)
opts = detectImportOptions(filename, 'FileType', 'text', 'Delimiter', '\t');
opts.DataLines = [nbHeaderLines + 1, Inf]; % Daten starten nach dem Header
opts.VariableNamesLine = nbHeaderLines;    % Spaltennamen stehen in der letzten Header-Zeile
opts.VariableNamingRule = 'preserve';      % Behält originale Namen wie "Ewe/V" und "<I>/mA"

data = readtable(filename, opts);

% Spalten über ihre Namen extrahieren (robust, falls sich die Reihenfolge ändert)
E_we = data.('Ewe/V');
I_mA = data.('<I>/mA');

% Einheiten & Referenz anpassen
E_we = E_we - 0.00; % Referenz-Korrektur
% I = I_mA * 1e-3;  % Umrechnung von mA in A
I = I_mA;           % Stromstärke in mA (passend zu ylabel)

%% 3. Peak-Analyse
% --- 1. Peak-Paar (Globales Maximum und Minimum) ---
max0 = max(I); % größter Wert der Stromstärke
index_max = find(I == max0, 1, 'first');

min0 = min(I); % minimale Stromstärke
index_min = find(I == min0, 1, 'first');

E_max = E_we(index_max);
E_min = E_we(index_min);
Diff = E_max - E_min;
Verschiebung = E_min + Diff/2; % Redoxpotential E_1/2 (1. Paar)

% --- 2. Peak-Paar (einstellbare Potentialbereiche in V) ---
% >>> HIER DIE GEWÜNSCHTEN BEREICHE [E_start, E_ende] ANPASSEN <<<
range_max2 = [-1, -0.8]; % Potentialbereich für das 2. Maximum
range_min2 = [-1.0, -0.9]; % Potentialbereich für das 2. Minimum

% Indizes innerhalb der gewählten Potentialbereiche finden
idx_range_max2 = find(E_we >= min(range_max2) & E_we <= max(range_max2));
idx_range_min2 = find(E_we >= min(range_min2) & E_we <= max(range_min2));

% 2. Maximum und zugehöriges Potential bestimmen
[max2, rel_idx_max2] = max(I(idx_range_max2));
index_max2 = idx_range_max2(rel_idx_max2);
E_max2 = E_we(index_max2);

% 2. Minimum und zugehöriges Potential bestimmen
[min2, rel_idx_min2] = min(I(idx_range_min2));
index_min2 = idx_range_min2(rel_idx_min2);
E_min2 = E_we(index_min2);

% Halbwertspotential des 2. Peak-Paars berechnen
Diff2 = E_max2 - E_min2;
Verschiebung2 = E_min2 + Diff2/2; % Redoxpotential E_1/2 (2. Paar)

% Optional: Werte im Command Window ausgeben
fprintf('1. Paar: E_max = %.3f V | E_min = %.3f V | E_1/2 = %.3f V\n', E_max, E_min, Verschiebung);
fprintf('2. Paar: E_max = %.3f V | E_min = %.3f V | E_1/2 = %.3f V\n', E_max2, E_min2, Verschiebung2);

%% 4. Abbildung erstellen
figure(4);
clf;
set(groot, 'DefaultTextInterpreter', 'LaTeX');
set(groot, 'DefaultAxesTickLabelInterpreter', 'LaTeX');
set(groot, 'DefaultAxesFontName', 'LaTeX');
set(groot, 'DefaultLegendInterpreter', 'LaTeX');

hold on
plot(E_we, I, 'LineWidth', 1.1, 'Color', 'blue');

% Optional: Gefundene Peaks im Plot markieren (zum Überprüfen der Bereiche)
% plot(E_max, max0, 'ro', 'MarkerSize', 6, 'LineWidth', 1.2);
% plot(E_min, min0, 'ro', 'MarkerSize', 6, 'LineWidth', 1.2);
% plot(E_max2, max2, 'ks', 'MarkerSize', 6, 'LineWidth', 1.2);
% plot(E_min2, min2, 'ks', 'MarkerSize', 6, 'LineWidth', 1.2);
hold off

% Legende mit beiden Halbwertspotentialen (und Komma statt Punkt)
% legendStr = strrep(sprintf('$E_{1/2,1}$ = %.3f V\n$E_{1/2,2}$ = %.3f V', ...
%     Verschiebung, Verschiebung2), '.', '{,}');
% legend(legendStr, 'Location', 'southeast');
% Nur Text (ohne Linie) unten rechts platzieren
textStr = strrep(sprintf('$E_{1/2,1}$ = %.3f V\n$E_{1/2,2}$ = %.3f V', ...
    Verschiebung, Verschiebung2), '.', '{,}');

text(0.95, 0.08, textStr, ...
    'Units', 'normalized', ...
    'HorizontalAlignment', 'right', ...
    'VerticalAlignment', 'bottom', ...
    'FontSize', 10, ...
    'Interpreter', 'LaTeX');

xlabel('Potential / V vs. Ag/$\mathrm{Ag^+}$');
ylabel('Stromst{\"a}rke / mA');

ax = gca;
xlim(ax, [-1.3, -0.1]);
ylim(ax, [-8e-2, 9e-2]);
ax.FontSize = 11;
% legend boxoff
pbaspect([3 2 1])
box on

% 1. Zuerst die endgültige Fenstergröße setzen
set(gcf, 'units', 'centimeter', 'Position', [0 0 12 8]);

% 2. MATLAB zwingen, die Ticks für diese Größe final zu berechnen
drawnow;

% 3. Erst jetzt die Dezimaltrennzeichen auf Komma umstellen
ax.XTickLabel = strrep(ax.XTickLabel, '.', '{,}');
ax.YTickLabel = strrep(ax.YTickLabel, '.', '{,}');

% exportgraphics(gcf,'CV_A05.pdf');
