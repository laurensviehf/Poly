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
% I = I_mA * 1e-3;      % Umrechnung von mA in A (passend zu ylabel)
I = I_mA;      % Umrechnung von mA in A (passend zu ylabel)

%% 3. Peak-Analyse
max0 = max(I); % nimmt den größten Wert der Stromstärke
index_max = find(I == max0, 1, 'first'); % sucht den ersten Index mit Maximalstrom

min0 = min(I); % Minimale Stromstärke
index_min = find(I == min0, 1, 'first'); % sucht den ersten Index mit Minimalstrom

E_max = E_we(index_max); % Potential beim Maximalstrom
E_min = E_we(index_min); % Potential beim Minimalstrom
Diff = E_max - E_min;    % Abstand zwischen Peak-Potentialen
Verschiebung = E_min + Diff/2; % Redoxpotential (E_1/2)

%% 4. Abbildung erstellen
figure(4);
clf;
set(groot, 'DefaultTextInterpreter', 'LaTeX');
set(groot, 'DefaultAxesTickLabelInterpreter', 'LaTeX');
set(groot, 'DefaultAxesFontName', 'LaTeX');
set(groot, 'DefaultLegendInterpreter', 'LaTeX');

hold on
plot(E_we, I, 'LineWidth', 1.1, 'Color', 'blue'); 
hold off

legend(sprintf('$E_{1/2}$ = %.3f V', Verschiebung), 'Location', 'southeast');
xlabel('Potential / V vs. Ag/$\mathrm{Ag^+}$');
ylabel('Stromst{\"a}rke / mA');

ax = gca;
xlim(ax, [-1.3, -0.1]); % Erstmal auskommentiert, da dein aktueller Scan laut Header von -0.2 bis -1.4 V geht
ylim(ax, [-8e-2, 9e-2]); % Erstmal auskommentiert, da dein aktueller Scan laut Header von -0.2 bis -1.4 V geht
ax.FontSize = 11;
legend boxoff
pbaspect([3 2 1])
box on

% --- Dezimaltrennzeichen auf Komma umstellen (mit sauberem LaTeX-Abstand) ---
ax.XTickLabel = strrep(ax.XTickLabel, '.', '{,}');
ax.YTickLabel = strrep(ax.YTickLabel, '.', '{,}');

% 1. Zuerst die endgültige Fenstergröße setzen
set(gcf, 'units', 'centimeter', 'Position', [0 0 12 8]);

% exportgraphics(gcf,'FullScan_part_FcCorrected_100mVs.pdf');
