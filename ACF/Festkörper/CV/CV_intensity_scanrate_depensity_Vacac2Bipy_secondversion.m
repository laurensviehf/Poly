close all;
clear variables;
clc;

%% ============================================================
% Einstellungen
% =============================================================
files = {
    '14_VacacBipy_10mVs_m2p2to0V_Ox_C01.txt'
    '15_VacacBipy_20mVs_m2p2to0V_Red_C01.txt'
    '16_VacacBipy_50mVs_m2to0V_Red_C01.txt'
    '17_VacacBipy_100mVs_m2to0V_Red_C01.txt'
    '18_VacacBipy_200mVs_m2to0V_Red_C01.txt'
    '19_VacacBipy_500mVs_m2to0V_Red_C01.txt'
    };

scanRates = [0.01; 0.02; 0.05; 0.10; 0.20; 0.50];
referenceCorrection = 0.4760;

%% ============================================================
% Parameter für Peak- und Baseline-Bereiche
% =============================================================
% Scan 1: VOR dem Umkehrpunkt (z.B. kathodischer Hinlauf / Reduktionen)
% Peak 1A
peakRange_1A     = [-1.576 -1.276];  
baseRange_1A     = [-0.976 -0.776];  % Bereich vor dem Peak für Baseline-Fit

% Peak 1B
peakRange_1B     = [-2.06 -1.726];  
baseRange_1B     = [-1.776 -1.676];  

% Scan 2: NACH dem Umkehrpunkt (z.B. anodischer Rücklauf / Reoxidationen)
% Peak 2A
peakRange_2A     = [-2.076 -1.876];  
baseRange_2A     = [-2.276 -2.176];  

% Peak 2B
peakRange_2B     = [-1.476 -1.176];  
baseRange_2B     = [-1.516 -1.456];  

%% ============================================================
% Speicher vorbereiten
% =============================================================
n = length(files);

Icorr_1A = zeros(n,1); Epeak_1A = zeros(n,1);
Icorr_1B = zeros(n,1); Epeak_1B = zeros(n,1);
Icorr_2A = zeros(n,1); Epeak_2A = zeros(n,1);
Icorr_2B = zeros(n,1); Epeak_2B = zeros(n,1);

farben = lines(n);

figure(1);
clf;
hold on;

%% ============================================================
% Schleife über alle Messungen
% =============================================================
for k = 1:n
    data = readtable(files{k});
    E = data{:,1} - referenceCorrection;
    I = data{:,2};
    
    % Umkehrpunkt am MINIMALEN Potential trennen
    [~, cut] = min(E);
    
    E_before = E(1:cut);
    I_before = I(1:cut);
    E_after  = E(cut:end);
    I_after  = I(cut:end);
    
    % --- Ast 1: Peak A & B auswerten (vor Minimum, z.B. Reduktion -> min) ---
    [Icorr_1A(k), Epeak_1A(k), p_1A] = fitPeak(E_before, I_before, peakRange_1A, baseRange_1A, 'min');
    [Icorr_1B(k), Epeak_1B(k), p_1B] = fitPeak(E_before, I_before, peakRange_1B, baseRange_1B, 'min');
    
    % --- Ast 2: Peak A & B auswerten (nach Minimum, z.B. Oxidation -> max) ---
    [Icorr_2A(k), Epeak_2A(k), p_2A] = fitPeak(E_after,  I_after,  peakRange_2A, baseRange_2A, 'max');
    [Icorr_2B(k), Epeak_2B(k), p_2B] = fitPeak(E_after,  I_after,  peakRange_2B, baseRange_2B, 'max');
    
    % --- CV Plot ---
    plot(E, I, 'Color', farben(k,:), 'LineWidth', 1.2, ...
        'DisplayName', sprintf('%.0f mV/s', scanRates(k)*1000));
    
    % --- Baselines plotten (Extrapolation) ---
    plotBaseline(p_1A, baseRange_1A, Epeak_1A(k), farben(k,:));
    plotBaseline(p_1B, baseRange_1B, Epeak_1B(k), farben(k,:));
    plotBaseline(p_2A, baseRange_2A, Epeak_2A(k), farben(k,:));
    plotBaseline(p_2B, baseRange_2B, Epeak_2B(k), farben(k,:));
end

hold off;
xlabel('Potential / V vs. Fc/$\mathrm{Fc^+}$', 'Interpreter', 'latex');
ylabel('Stromst{\"a}rke / A', 'Interpreter', 'latex');
legend('Location', 'southeast');
legend boxoff;
box on;
pbaspect([3 2 1]);

%% ============================================================
% RANDLES-SEVCIK-PLOTS
% ============================================================

sqrt_nu = sqrt(scanRates);

x_fit = linspace(min(sqrt_nu), max(sqrt_nu), 100);


%% ============================================================
% SIGNAL A: 1A (Reduktion) und 2B (Oxidation)
% =============================================================

figure(2);
clf;
hold on;

% ------------------------------------------------------------
% Reduktion 1A
% ------------------------------------------------------------

% Betrag für die Bestimmung der Geraden
p_red_A = polyfit(sqrt_nu, abs(Icorr_1A), 1);

% Gerade spiegeln -> negative Stromstärke
y_fit_red_A = -polyval(p_red_A, x_fit);

% Datenpunkte ebenfalls negativ darstellen
y_red_A = -abs(Icorr_1A);

plot(sqrt_nu, y_red_A, 'o', ...
    'Color', 'r', ...
    'MarkerFaceColor', 'r', ...
    'DisplayName', 'Reduktion');

% Graue gespiegelte Regressionsgerade
plot(x_fit, y_fit_red_A, '-', ...
    'Color', 'r', ...
    'LineWidth', 1.1, ...
    'HandleVisibility', 'off');


% ------------------------------------------------------------
% Oxidation 2B
% ------------------------------------------------------------

p_ox_A = polyfit(sqrt_nu, Icorr_2B, 1);

y_fit_ox_A = polyval(p_ox_A, x_fit);

plot(sqrt_nu, Icorr_2B, 's', ...
    'Color', 'b', ...
    'MarkerFaceColor', 'b', ...
    'DisplayName', 'Oxidation');

plot(x_fit, y_fit_ox_A, '-', ...
    'Color', 'b', ...
    'LineWidth', 1.1, ...
    'HandleVisibility', 'off');

% Gespiegelte Reduktion

plot(x_fit, abs(y_fit_red_A), '-', ...
    'Color', [0.5 0.5 0.5], ...
    'LineWidth', 1.1, ...
    'DisplayName', 'Gespiegelte Reduktion');
%% Formatierung

xlabel('$\sqrt{\nu}$ / $\sqrt{\mathrm{V\,s^{-1}}}$', ...
    'Interpreter', 'latex', ...
    'FontSize', 11);

ylabel('$I_\mathrm{p}$ / A', ...
    'Interpreter', 'latex', ...
    'FontSize', 11);

legend('Location', 'northwest');
legend boxoff;

ax = gca;
ax.FontSize = 11;

box on;
pbaspect([3 2 1]);

hold off;

set(gcf,'units', 'centimeter','Position',[0 0 15 10]);
% exportgraphics(gcf,'CV_Vacac2Bipy_RandelsSevcik_Reduktion1.pdf');
% saveas(gcf, 'partScan_Reduction_part_FcCorrected_10mVs', 'svg');
% saveas(gcf, 'partScan_Reduction_part_FcCorrected_10mVs', 'png');

%% ============================================================
% SIGNAL B: 1B (Reduktion) und 2A (Oxidation)
% =============================================================

figure(3);
clf;
hold on;

% ------------------------------------------------------------
% Reduktion 1B
% ------------------------------------------------------------

p_red_B = polyfit(sqrt_nu, abs(Icorr_1B), 1);

% Gerade spiegeln
y_fit_red_B = -polyval(p_red_B, x_fit);

% Datenpunkte negativ
y_red_B = -abs(Icorr_1B);

plot(sqrt_nu, y_red_B, 'o', ...
    'Color', 'r', ...
    'MarkerFaceColor', 'r', ...
    'DisplayName', 'Reduktion');

% Gespiegelte Regressionsgerade
plot(x_fit, y_fit_red_B, '-', ...
    'Color', 'r', ...
    'LineWidth', 1.1, ...
    'HandleVisibility', 'off');



% ------------------------------------------------------------
% Oxidation 2A
% ------------------------------------------------------------

p_ox_B = polyfit(sqrt_nu, Icorr_2A, 1);

y_fit_ox_B = polyval(p_ox_B, x_fit);

plot(sqrt_nu, Icorr_2A, 's', ...
    'Color', 'b', ...
    'MarkerFaceColor', 'b', ...
    'DisplayName', 'Oxidation');

plot(x_fit, y_fit_ox_B, '-', ...
    'Color', 'b', ...
    'LineWidth', 1.1, ...
    'HandleVisibility', 'off');

% Gespiegelte Reduktion

plot(x_fit, abs(y_fit_red_B), '-', ...
    'Color', [0.5 0.5 0.5], ...
    'LineWidth', 1.1, ...
    'DisplayName', 'Gespiegelte Reduktion');
%% Formatierung

xlabel('$\sqrt{\nu}$ / $\sqrt{\mathrm{V\,s^{-1}}}$', ...
    'Interpreter', 'latex', ...
    'FontSize', 11);

ylabel('$I_\mathrm{p}$ / A', ...
    'Interpreter', 'latex', ...
    'FontSize', 11);

legend('Location', 'northwest');
legend boxoff;

ax = gca;
ax.FontSize = 11;

box on;
pbaspect([3 2 1]);

hold off;

set(gcf,'units', 'centimeter','Position',[0 0 15 10]);
exportgraphics(gcf,'CV_Vacac2Bipy_RandelsSevcik_Reduktion2.pdf');
% saveas(gcf, 'partScan_Reduction_part_FcCorrected_10mVs', 'svg');
% saveas(gcf, 'partScan_Reduction_part_FcCorrected_10mVs', 'png');
%% ============================================================
% VERHÄLTNISSE DER PEAKSTRÖME UND POTENTIALDIFFERENZEN
% ============================================================

% ------------------------------------------------------------
% Stromverhältnisse
% ------------------------------------------------------------

% Direktes Verhältnis inklusive Vorzeichen
I_ratio_1A_2B = Icorr_1A ./ Icorr_2B;
I_ratio_1B_2A = Icorr_1B ./ Icorr_2A;

% Verhältnis der Beträge
I_ratio_abs_1A_2B = abs(Icorr_1A) ./ abs(Icorr_2B);
I_ratio_abs_1B_2A = abs(Icorr_1B) ./ abs(Icorr_2A);


% ------------------------------------------------------------
% Potentialdifferenzen
% ------------------------------------------------------------

DeltaE_1A_2B = abs(Epeak_1A - Epeak_2B);
DeltaE_1B_2A = abs(Epeak_1B - Epeak_2A);


%% ============================================================
% Ergebnisse ausgeben
% ============================================================

fprintf('\n');
fprintf('============================================================\n');
fprintf('VERHÄLTNISSE UND POTENTIALDIFFERENZEN\n');
fprintf('============================================================\n');

fprintf('\nStromverhältnisse:\n');

fprintf('\nI(1A) / I(2B):\n');
for k = 1:n
    fprintf('%.0f mV/s: %.4f   (Betrag: %.4f)\n', ...
        scanRates(k)*1000, ...
        I_ratio_1A_2B(k), ...
        I_ratio_abs_1A_2B(k));
end

fprintf('\nI(1B) / I(2A):\n');
for k = 1:n
    fprintf('%.0f mV/s: %.4f   (Betrag: %.4f)\n', ...
        scanRates(k)*1000, ...
        I_ratio_1B_2A(k), ...
        I_ratio_abs_1B_2A(k));
end


fprintf('\n');
fprintf('Potentialdifferenzen:\n');

fprintf('\n|E(1A) - E(2B)|:\n');
for k = 1:n
    fprintf('%.0f mV/s: %.4f V\n', ...
        scanRates(k)*1000, ...
        DeltaE_1A_2B(k));
end

fprintf('\n|E(1B) - E(2A)|:\n');
for k = 1:n
    fprintf('%.0f mV/s: %.4f V\n', ...
        scanRates(k)*1000, ...
        DeltaE_1B_2A(k));
end

%% ============================================================
% Hilfsfunktionen (lokal im Skript)
% ============================================================
function [Icorr, Epeak, p_base] = fitPeak(E_segment, I_segment, peakRange, baseRange, extremumType)
    % Peakbereich isolieren
    idx_p = E_segment >= min(peakRange) & E_segment <= max(peakRange);
    Ep = E_segment(idx_p);
    Ip = I_segment(idx_p);
    
    if strcmpi(extremumType, 'max')
        [Iraw, idx_ext] = max(Ip);
    else
        [Iraw, idx_ext] = min(Ip);
    end
    Epeak = Ep(idx_ext);
    
    % Baselinebereich isolieren & fitten
    idx_b = E_segment >= min(baseRange) & E_segment <= max(baseRange);
    Eb = E_segment(idx_b);
    Ib = I_segment(idx_b);
    
    p_base = polyfit(Eb, Ib, 1);
    Ibase_at_peak = polyval(p_base, Epeak);
    
    % Korrigierter Strom
    Icorr = Iraw - Ibase_at_peak;
end

function plotBaseline(p, baseRange, Epeak, color)
    E_vals = linspace(min([baseRange, Epeak]), max([baseRange, Epeak]), 60);
    I_vals = polyval(p, E_vals);
    plot(E_vals, I_vals, '--', 'Color', color, 'HandleVisibility', 'off');
end

function plotAndFitRS(x, y, x_fit, col, marker, labelName)
    p = polyfit(x, y, 1);
    y_fit = polyval(p, x_fit);
    plot(x, y, marker, 'Color', col, 'MarkerFaceColor', col, 'DisplayName', labelName);
    plot(x_fit, y_fit, '-', 'Color', col, 'LineWidth', 1.1, 'HandleVisibility', 'off');
end