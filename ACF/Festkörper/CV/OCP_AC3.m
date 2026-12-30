close all;
clear variables;

filename = 'AC3_0p1BaCl2_ref3_CS2_VSe2_elektrode3_01_OCV_C02.mpt'; % <-- Hier den exakten Dateinamen eintragen

%% 1. Anzahl der Header-Zeilen automatisch auslesen
fid = fopen(filename, 'r');
if fid == -1
    error('Datei konnte nicht geöffnet werden: %s', filename);
end
fgetl(fid); % Erste Zeile überspringen ("EC-Lab ASCII FILE")
headerLineStr = fgetl(fid); % Zweite Zeile ("Nb header lines : XX")
fclose(fid);

% Zahl aus der zweiten Zeile extrahieren
nbHeaderLines = sscanf(headerLineStr, 'Nb header lines : %d');

%% 2. Daten einlesen (Tab-getrennt, mit übersprungenem Header)
opts = detectImportOptions(filename, 'FileType', 'text', 'Delimiter', '\t');
opts.DataLines = [nbHeaderLines + 1, Inf]; % Daten starten nach dem Header
opts.VariableNamesLine = nbHeaderLines;    % Spaltennamen stehen in der letzten Header-Zeile
opts.VariableNamingRule = 'preserve';      % Behält originale Namen wie "time/s" und "Ewe/V"

data = readtable(filename, opts);

% Spalten über ihre Namen extrahieren
t = data.('time/s');
E_we = data.('<Ewe/V>');

% Optional: Referenz-Korrektur (falls nötig, sonst auf 0 lassen oder auskommentieren)
% E_we = E_we - 0.4760;

%% 3. Kennwerte berechnen (z. B. finales OCP / Mittelwert)
ocp_end = E_we(end);
ocp_mean = mean(E_we);

%% 4. Abbildung erstellen
figure(5);
clf;
set(groot, 'DefaultTextInterpreter', 'LaTeX');
set(groot, 'DefaultAxesTickLabelInterpreter', 'LaTeX');
set(groot, 'DefaultAxesFontName', 'LaTeX');
set(groot, 'DefaultLegendInterpreter', 'LaTeX');

hold on
plot(t, E_we, 'LineWidth', 1.2, 'Color', 'blue');
hold off

% Legende ebenfalls mit Komma statt Punkt
legendStr = strrep(sprintf('$E_{\\mathrm{OCP, 1}}$ = %.3f V', ocp_end), '.', '{,}');
legend(legendStr, 'Location', 'southeast');

xlabel('Zeit / s');
ylabel('Elektrodenpotential / V');

ax = gca;
ax.FontSize = 11;
legend boxoff
pbaspect([3 2 1])
box on
grid off

% 1. Zuerst die endgültige Fenstergröße setzen
set(gcf, 'units', 'centimeter', 'Position', [0 0 12 8]);

% 2. MATLAB zwingen, die Ticks für diese Größe final zu berechnen
drawnow;

% 3. Erst jetzt die Dezimaltrennzeichen ersetzen
ax.XTickLabel = strrep(ax.XTickLabel, '.', '{,}');
ax.YTickLabel = strrep(ax.YTickLabel, '.', '{,}');

% exportgraphics(gcf, 'OCP_Elektrode3.2.pdf');
