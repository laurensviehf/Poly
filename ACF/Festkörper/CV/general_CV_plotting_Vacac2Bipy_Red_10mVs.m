
data = readtable('21_VacacBipy_10mVs_0to2V_Ox_repeat_C01.txt');
E_we = data{:,1};
I = data{:,2};
E_we = E_we-0.476;

data2 = readtable('22_VacacBipy_20mVs_0to2V_Ox_repeat_C01.txt');
E_we_2 = data2{:,1};
I_2 = data2{:,2};
E_we_2 = E_we_2-0.476;


data3 = readtable('23_VacacBipy_50mVs_0to2V_Ox_repeat_C01.txt');
E_we_3 = data3{:,1};
I_3 = data3{:,2};
E_we_3 = E_we_3-0.476;




data4 = readtable('24_VacacBipy_100mVs_0to2V_Ox_repeat_C01.txt');
E_we_4 = data4{:,1};
I_4 = data4{:,2};
E_we_4 = E_we_4-0.476;



data5 = readtable('25_VacacBipy_200mVs_0to2V_Ox_repeat_C01.txt');
E_we_5 = data5{:,1};
I_5 = data5{:,2};
E_we_5 = E_we_5-0.476;


data6 = readtable('26_VacacBipy_500mVs_0to2V_Ox_repeat_C01.txt');
E_we_6 = data6{:,1};
I_6 = data6{:,2};
E_we_6 = E_we_6-0.476;

dataset = {data, data2, data3, data4, data5, data6};
% E_we_6 = E_we_6(1:1601);
% I_6 = I_6(1:1601);
% 
% 
% 
% data7 = importdata('20260129_175458_005_background_afterBaseBath_2p00_-2p00_pos.cv.dat');
% E_we_7 = data7(:,1);
% I_7 = data7(:,2);
% 
% 
% dataFc = importdata('20260129_182549_014_Neocuprine_fullScan_100mVs_Fc_2p00_-2p00_pos.cv.dat');
% E_we_Fc = dataFc(:,1);
% I_Fc = dataFc(:,2);


% E_we_7 = E_we_7(1:1601);
% I_7 = I_7(1:1601);
%  data3 = importdata('20250507_142540_08_TEMPO_TBAPF6_0.5M_100mVs_1p50_0p00_pos.cv.dat');
% E_we_3 = data3(:,1);
% I_3 = data3(:,2);
% % E_we_3 = E_we_3 -0.495;

max0 = max(I); %nimmt den größten Wert der Stromstärke
index_max = find(I == max0); %sucht alle werte die dieser entspricht
index_max = index_max(1); %nimmt ersten wert falls mehrere max besitzen
I_0 = I(1:4007); %Zeilen 1 bis 5401 werden untersucht
min0 = min(I_0); % Minimale Stromstärke
index_min = find(I_0 == min0); %Zeilen mit minimaler Stromstärke
index_min = index_min(1); % erste Zeile mit minimaler Stromstärke
E_max = E_we(index_max); %Potential beim Maximalstrom
E_min = E_we(index_min); %Potential beim Minimalstrom
Diff = E_max - E_min; %Abstand zwischen Peak-Potentialen
Verschiebung = E_min + Diff/2; %Redoxpotential

%% Zweites Signal
%{
I_1 = I(833:2715);
max1 = max(I_1); %nimmt den größten Wert der Stromstärke
index_max1 = find(I == max1); %sucht alle werte die dieser entspricht
index_max1 = index_max1(1); %nimmt ersten wert falls mehrere max besitzen
I_0 = I(833:2715); %Zeilen 1 bis 5401 werden untersucht
min1 = min(I_0); % Minimale Stromstärke
index_min1 = find(I_0 == min1); %Zeilen mit minimaler Stromstärke
index_min1 = index_min1(1); % erste Zeile mit minimaler Stromstärke
E_max1 = E_we(index_max1); %Potential beim Maximalstrom
E_min1 = E_we(index_min1); %Potential beim Minimalstrom
Diff1 = E_max1 - E_min1; %Abstand zwischen Peak-Potentialen
Verschiebung1 = E_min1 + Diff1/2; %Redoxpotential
%}
%% Abbildung erstellen
Farben = nebula(6);

figure(4);
clf;
set(groot, 'DefaultTextInterpreter', 'LaTeX');
set(groot, 'DefaultAxesTickLabelInterpreter', 'LaTeX');
set(groot, 'DefaultAxesFontName', 'LaTeX');
set(groot, 'DefaultLegendInterpreter', 'LaTeX');
hold on
plot(E_we, I, ...
    'LineWidth', 1.1, ...
    'Color', Farben(1,:)); 

plot(E_we_2, I_2, ...
    'LineWidth', 1.1, ...
    'Color', Farben(2,:)); 

plot(E_we_3, I_3, ...
    'LineWidth', 1.1, ...
    'Color', Farben(3,:)); 

plot(E_we_4, I_4, ...
    'LineWidth', 1.1, ...
    'Color', Farben(4,:)); 

plot(E_we_5, I_5, ...
    'LineWidth', 1.1, ...
    'Color', Farben(5,:)); 

plot(E_we_6, I_6, ...
    'LineWidth', 1.1, ...
    'Color', Farben(6,:)); 
%plot(E_we_3-0.515,I_3); 

% plot(E_we_7-0.575, I_7);
% plot(E_we_Fc, I_Fc);
hold off
%set(gca, 'XDir','reverse')
%set(gca, 'YDir', 'reverse')
%legend('full scan', 'background');
% legend('full Scan', 'part Scan');
legend('10 mVs$^{-1}$', '20 mVs$^{-1}$', '50 mVs$^{-1}$', '100 mVs$^{-1}$', '200 mVs$^{-1}$', '500 mVs$^{-1}$', 'FontSize', 11);
% legend(sprintf('$E_{1/2,1}$ = %.3f V, $E_{1/2,2}$ = %.3f V', ...
%     Verschiebung, Verschiebung1));
% legend(sprintf('$E_{1/2}$ = %.3f V', ...
%     Verschiebung));
legend('Location','northwest');
xlabel('Spannung / V vs. Fc/$\mathrm{Fc^+}$','FontSize',11);
ylabel('Stromst{\"a}rke / A', 'FontSize',11);
ax = gca;
xlim(ax, [-0.676 1.72351]);
ax.FontSize = 11;
legend boxoff
pbaspect([3 2 1])
box on
set(gcf,'units', 'centimeter','Position',[0 0 15 10]);
% exportgraphics(gcf,'Vacac2Bipy_oxidation_Scanrates.pdf');
% saveas(gcf, 'partScan_Reduction_part_FcCorrected_10mVs', 'svg');
% saveas(gcf, 'partScan_Reduction_part_FcCorrected_10mVs', 'png');


