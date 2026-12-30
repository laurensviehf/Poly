close all;
clear variables;

%% 1. Dateien, Legenden-Labels und OCP-Werte definieren
% >>> HIER EINFACH IN ALLEN 3 BLÖCKEN DIE GLEICHEN ZEILEN MIT % AUSKOMMENTIEREN <<<
files = {
    'AC3_0p1BaCl2_ref3_CS_VSe2_neu_02_CV_C02.mpt';          % Messung 1
    'AC3_0p1BaCl2_ref3_CS2_VSe2_elektrode2_02_CV_C02.mpt';  % Messung 2
    % 'AC3_0p1BaCl2_ref3_CS2_VSe2_elektrode3_02_CV_C02.mpt';  % Messung 3
    'AC3_0p1BaCl2_ref3_CS2_VSe2_elektrode3.2_02_CV_C02.mpt';% Messung 4
};

labels = {
    'Elektrode 1';                                          % Label 1
    'Elektrode 2';                                          % Label 2
    % 'Elektrode 3';                                          % Label 3
    'Elektrode 3';                                        % Label 4
};

% Individuelle OCP-Werte in V (werden jeweils vom Potential abgezogen)
E_ocp = [
    -0.106755840000000;                                                 % OCP Messung 1
    -0.085414529000000;                                                 % OCP Messung 2
    % 0.000;                                                 % OCP Messung A05
    -0.101966230000000;                                                 % OCP Messung 3
];

%% 1b. Farbverlauf auswählen
% Beliebige MATLAB-Colormap eintragen, z. B.:
% 'parula', 'turbo', 'jet', 'hsv', 'hot', 'cool', 'spring',
% 'summer', 'autumn', 'winter', 'gray', 'bone', 'copper', 'abyss'
colormapName = 'abyss';

nFiles = length(files);
% Erzeugt automatisch genau so viele Farben wie aktive Dateien
% (0.15 bis 0.85 schneidet sehr helle/dunkle Ränder ab – für den vollen Verlauf einfach linspace(0,1,nFiles) nutzen)
fullMap = feval(colormapName, 256);
idx = round(linspace(1, 256, nFiles));
colors = fullMap(idx, :);

%% 2. Abbildung vorbereiten
figure(4);
clf;
set(groot, 'DefaultTextInterpreter', 'LaTeX');
set(groot, 'DefaultAxesTickLabelInterpreter', 'LaTeX');
set(groot, 'DefaultAxesFontName', 'LaTeX');
set(groot, 'DefaultLegendInterpreter', 'LaTeX');

hold on
legendEntries = cell(nFiles, 1);

%% 3. Alle aktiven Dateien einlesen, auswerten und plotten
for k = 1:nFiles
    filename = files{k};
    
    % --- Anzahl der Header-Zeilen automatisch auslesen ---
    fid = fopen(filename, 'r');
    if fid == -1
        error('Datei konnte nicht geöffnet werden: %s', filename);
    end
    fgetl(fid); % Erste Zeile überspringen ("EC-Lab ASCII FILE")
    headerLineStr = fgetl(fid); % Zweite Zeile ("Nb header lines : XX")
    fclose(fid);
    
    nbHeaderLines = sscanf(headerLineStr, 'Nb header lines : %d');
    
    % --- Daten einlesen ---
    opts = detectImportOptions(filename, 'FileType', 'text', 'Delimiter', '\t');
    opts.DataLines = [nbHeaderLines + 1, Inf];
    opts.VariableNamesLine = nbHeaderLines;
    opts.VariableNamingRule = 'preserve';
    
    data = readtable(filename, opts);
    
    % --- Spalten extrahieren (robust gegen Text & Dezimalkommas) ---
    raw_E = data.('Ewe/V');
    raw_I = data.('<I>/mA');
    
    if ~isnumeric(raw_E)
        raw_E = str2double(strrep(string(raw_E), ',', '.'));
    end
    if ~isnumeric(raw_I)
        raw_I = str2double(strrep(string(raw_I), ',', '.'));
    end
    
    % Eventuelle NaN-Zeilen entfernen & individuellen OCP-Wert abziehen
    valid = ~isnan(raw_E) & ~isnan(raw_I);
    E_we = raw_E(valid) + E_ocp(k);
    I = raw_I(valid); % mA -> A
    
    % --- Peak-Analyse ---
    % max0 = max(I);
    % index_max = find(I == max0, 1, 'first');
    % 
    % min0 = min(I);
    % index_min = find(I == min0, 1, 'first');
    
    % E_max = E_we(index_max);
    % E_min = E_we(index_min);
    % Diff = E_max - E_min;
    % Verschiebung = E_min + Diff/2; % Redoxpotential (E_1/2)
    
    % --- Kurve plotten mit Farbe aus dem gewählten Verlauf ---
    plot(E_we, I, 'LineWidth', 1.2, 'Color', colors(k, :));
    
    % Legenden-Eintrag (nur Label, ohne E_1/2)
    legendEntries{k} = labels{k};
    % legendEntries{k} = sprintf('%s ($E_{1/2}$ = %.3f V)', labels{k}, Verschiebung);
end

hold off

%% 4. Achsen, Legende und Formatierung
legend(legendEntries, 'Location', 'southeast', 'Interpreter', 'latex');
xlabel('Potential / V vs. OCP', 'Interpreter', 'latex');
ylabel('Stromst{\"a}rke / mA', 'Interpreter', 'latex');

ax = gca;
% xlim(ax, [-2.80148 1.79947]);
ax.FontSize = 11;
legend boxoff
pbaspect([3 2 1])
box on

% --- Dezimaltrennzeichen auf Komma umstellen (mit sauberem LaTeX-Abstand) ---
ax.XTickLabel = strrep(ax.XTickLabel, '.', '{,}');
ax.YTickLabel = strrep(ax.YTickLabel, '.', '{,}');

set(gcf,'units', 'centimeter','Position',[0 0 12 8]);

% exportgraphics(gcf, 'CV_Vergleich.pdf');
