close all;
clear variables;
clc;

%% ============================================================
% Einstellungen
% =============================================================

% Dateinamen der 6 Messungen
files = {
    '03_V(acac)3_syn_10mVs_1p5to0_oxidation_C02.txt'
    '04_V(acac)3_syn_20mVs_1p5to0_oxidation_C02.txt'
    '05_V(acac)3_syn_50mVs_1p5to0_oxidation_C02.txt'
    '06_V(acac)3_syn_100mVs_1p5to0_oxidation_C02.txt'
    '07_V(acac)3_syn_200mVs_1p5to0_oxidation_C02.txt'
    '08_V(acac)3_syn_500mVs_1p5to0_oxidation_C02.txt'
    };

% Scanraten in V/s
scanRates = [
    0.01
    0.02
    0.05
    0.10
    0.20
    0.50
    ];

% Referenzkorrektur
referenceCorrection = 0.4760;


%% ============================================================
% Parameter für Peak- und Baseline-Bereiche
% =============================================================

% Hier müssen die Potentialbereiche angepasst werden!
%
% Positive Peaks:
% Bereich, in dem der Peak gesucht wird
peakRangePos = [0.2 1.2];

% Bereich VOR dem positiven Peak für Baseline
baselineRangePos = [0.0 0.11];


% Negative Peaks:
% Bereich, in dem der Peak gesucht wird
peakRangeNeg = [0 0.4];

% Bereich VOR dem negativen Peak für Baseline
baselineRangeNeg = [0.5 0.86];


%% ============================================================
% Speicher vorbereiten
% =============================================================

nMeasurements = length(files);

I_peak_pos_raw = zeros(nMeasurements,1);
I_peak_neg_raw = zeros(nMeasurements,1);

I_baseline_pos = zeros(nMeasurements,1);
I_baseline_neg = zeros(nMeasurements,1);

I_peak_pos_corr = zeros(nMeasurements,1);
I_peak_neg_corr = zeros(nMeasurements,1);

E_peak_pos = zeros(nMeasurements,1);
E_peak_neg = zeros(nMeasurements,1);


%% ============================================================
% Abbildung für alle CVs
% =============================================================

figure(1);
clf;
hold on;

farben = lines(nMeasurements);


%% ============================================================
% Schleife über alle Messungen
% =============================================================

for k = 1:nMeasurements

    %% Daten einlesen
    
    data = readtable(files{k});
    
    E = data{:,1};
    I = data{:,2};
    
    % Referenzkorrektur
    E = E - referenceCorrection;
    
    %% ========================================================
    % CV am maximalen Potential trennen
    % ========================================================

    % Maximales Potential und Position bestimmen
    [~, cut] = max(E);

    % Erster Scanast: vor dem maximalen Potential
    E_before = E(1:cut);
    I_before = I(1:cut);

    % Zweiter Scanast: nach dem maximalen Potential
    E_after = E(cut:end);
    I_after = I(cut:end);

    %% ========================================================
% CV am maximalen Potential trennen
% ========================================================

% Position des maximalen Potentials bestimmen
[~, cut] = max(E);

% Erster Scanast: vor maximalem Potential
E_before = E(1:cut);
I_before = I(1:cut);

% Zweiter Scanast: nach maximalem Potential
E_after = E(cut:end);
I_after = I(cut:end);


%% ========================================================
% Positiver Peak
% =========================================================

% Bereich auswählen - NUR vor dem Cut
idx_peak_pos = E_before >= peakRangePos(1) & ...
               E_before <= peakRangePos(2);

E_peak_search_pos = E_before(idx_peak_pos);
I_peak_search_pos = I_before(idx_peak_pos);

% Maximum bestimmen
[Imax, idx_local] = max(I_peak_search_pos);

Emax = E_peak_search_pos(idx_local);


%% ========================================================
% Baseline für positiven Peak
% =========================================================

% Baselinebereich ebenfalls nur vor dem Cut
idx_base_pos = E_before >= baselineRangePos(1) & ...
               E_before <= baselineRangePos(2);

E_base_pos = E_before(idx_base_pos);
I_base_pos = I_before(idx_base_pos);

% Lineare Regression
p_pos = polyfit(E_base_pos, I_base_pos, 1);

% Baseline an Peakposition bestimmen
Ibase_pos = polyval(p_pos, Emax);

% Korrigierter Peakstrom
Icorr_pos = Imax - Ibase_pos;


%% ========================================================
% Negativer Peak
% =========================================================

% Bereich auswählen - NUR nach dem Cut
idx_peak_neg = E_after >= peakRangeNeg(1) & ...
               E_after <= peakRangeNeg(2);

E_peak_search_neg = E_after(idx_peak_neg);
I_peak_search_neg = I_after(idx_peak_neg);

% Minimum bestimmen
[Imin, idx_local] = min(I_peak_search_neg);

Emin = E_peak_search_neg(idx_local);


%% ========================================================
% Baseline für negativen Peak
% =========================================================

% Baselinebereich ebenfalls nur nach dem Cut
idx_base_neg = E_after >= baselineRangeNeg(1) & ...
               E_after <= baselineRangeNeg(2);

E_base_neg = E_after(idx_base_neg);
I_base_neg = I_after(idx_base_neg);

% Lineare Regression
p_neg = polyfit(E_base_neg, I_base_neg, 1);

% Baseline an Peakposition bestimmen
Ibase_neg = polyval(p_neg, Emin);

% Korrigierter Peakstrom
Icorr_neg = Imin - Ibase_neg;

%% Verhältnis pos zu neg

Ivarhalten = Icorr_pos / abs(Icorr_neg);
    %% ========================================================
    % Ergebnisse speichern
    % =========================================================
    
    I_peak_pos_raw(k) = Imax;
    I_peak_neg_raw(k) = Imin;
    
    I_baseline_pos(k) = Ibase_pos;
    I_baseline_neg(k) = Ibase_neg;
    
    I_peak_pos_corr(k) = Icorr_pos;
    I_peak_neg_corr(k) = Icorr_neg;
    
    E_peak_pos(k) = Emax;
    E_peak_neg(k) = Emin;
    
    Ivarhaltenalle(k) = Ivarhalten;

    %% ========================================================
    % CV plotten
    % =========================================================
    
    % plot(E, I, ...
    %     'Color', farben(k,:), ...
    %     'LineWidth', 1.2, ...
    %     'DisplayName', sprintf('%.0f mV/s', scanRates(k)*1000));
    % 
    
    % %% Baselines darstellen
    % 
    % % Positive Baseline extrapolieren
    % E_fit_pos = linspace(min(baselineRangePos), Emax, 100);
    % I_fit_pos = polyval(p_pos, E_fit_pos);
    % 
    % plot(E_fit_pos, I_fit_pos, '--', ...
    %     'Color', farben(k,:), ...
    %     'HandleVisibility', 'off');
    % 
    % 
    % % Negative Baseline extrapolieren
    % E_fit_neg = linspace(Emin, max(baselineRangeNeg), 100);
    % I_fit_neg = polyval(p_neg, E_fit_neg);
    % 
    % plot(E_fit_neg, I_fit_neg, '--', ...
    %     'Color', farben(k,:), ...
    %     'HandleVisibility', 'off');

end

% hold off;
% 
% xlabel('Potential / V vs. Fc/$\mathrm{Fc^+}$');
% ylabel('Stromst{\"a}rke / A');
% 
% legend('Location', 'best');
% legend boxoff;
% 
% box on;
% pbaspect([3 2 1]);

%% ============================================================
% RANDLES-SEVCIK-PLOT
% Peakstrom gegen Wurzel der Scanrate
% ============================================================

% Wurzel der Scanrate
sqrt_scanRates = sqrt(scanRates);


% ------------------------------------------------------------
% Lineare Regression
% ------------------------------------------------------------

% Positiver Peak
p_pos_RS = polyfit(sqrt_scanRates, I_peak_pos_corr, 1);

% Negativer Peak
% Betrag verwenden, da der kathodische Peakstrom negativ ist
p_neg_RS = polyfit(sqrt_scanRates, I_peak_neg_corr, 1);


% Werte für Regressionsgeraden
x_fit = linspace(min(sqrt_scanRates), ...
    max(sqrt_scanRates), 100);

y_fit_pos = polyval(p_pos_RS, x_fit);
y_fit_neg = polyval(p_neg_RS, x_fit);


%% ============================================================
% Zweite Abbildung
% ============================================================

figure(2);
clf;
hold on;


% Messwerte positiver Peak
plot(sqrt_scanRates, I_peak_pos_corr, 'o', ...
    'Color', farben(1,:), ...
    'MarkerFaceColor', farben(1,:), ...
    'MarkerSize', 7, ...
    'DisplayName', 'Oxidation');


% Messwerte negativer Peak
plot(sqrt_scanRates, I_peak_neg_corr, 's', ...
    'Color', farben(2,:), ...
    'MarkerFaceColor', farben(2,:), ...
    'MarkerSize', 7, ...
    'DisplayName', 'Reduktion');


% Regressionsgerade positiver Peak
plot(x_fit, y_fit_pos, '-', ...
    'Color', farben(1,:), ...
    'LineWidth', 1.1, ...
    'HandleVisibility', 'off');


% Regressionsgerade negativer Peak
plot(x_fit, y_fit_neg, '-', ...
    'Color', farben(2,:), ...
    'LineWidth', 1.1, ...
    'HandleVisibility', 'off');


%% Achsenbeschriftung

xlabel('$\sqrt{\nu}$ / $\sqrt{\mathrm{V\,s^{-1}}}$', 'FontSize',11);
ylabel('$I_\mathrm{p}$ / A', 'FontSize',11);

legend('Location', 'northwest');
legend boxoff;

ax = gca;
ax.FontSize = 11;
ax.LineWidth = 1;

box on;

pbaspect([3 2 1]);

hold off;


set(gcf,'Units', 'centimeter','Position',[0 0 15 10]);

% exportgraphics(gcf, 'CV_Vacac3_RandelsSevcik_Oxidation.pdf');
% saveas(gcf, 'UVVis_inactive_THF', 'svg');
% saveas(gcf, 'UVVis_inactive_DCM_THF', 'png');