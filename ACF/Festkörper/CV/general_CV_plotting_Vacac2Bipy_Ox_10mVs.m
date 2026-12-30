clear all
data = readtable('03_V(acac)3_syn_10mVs_1p5to0_oxidation_C02.txt');
E_we = data{:,1};
I = data{:,2};
E_we = E_we-0.4006;

% data3 = importdata('20260226_161532_07_0p25Vtom0p75V_300mVs_1cycles_0p25_-0p75_pos.cv.dat');
% 
% E_we_3 = data3(:,1);
% I_3 = data3(:,2);

% data2 = importdata('20260129_181625_010_Neocuprine_fullScan_100mVs_0p5tom1_reverse_0p50_-1p00_pos.cv.dat');
% E_we_2 = data2(:,1);
% I_2 = data2(:,2);
% 
% 
% data4 = importdata('20260129_181939_012_Neocuprine_fullScan_100mVs_0p5to1_1p00_0p50_pos.cv.dat');
% E_we_4 = data4(:,1);
% I_4 = data4(:,2);
% 
% 
% 
% data5 = importdata('20260129_182156_013_Neocuprine_fullScan_100mVs_1to2_2p00_0p50_pos.cv.dat');
% E_we_5 = data5(:,1);
% I_5 = data5(:,2);
% 
% 
% data6 = importdata('20260129_180113_006_Neocuprine_fullScan_100mVs_2p00_-2p00_pos.cv.dat');
% E_we_6 = data6(:,1);
% I_6 = data6(:,2);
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
I_0 = I(1:3387); %Zeilen 1 bis 5401 werden untersucht
min0 = min(I_0); % Minimale Stromstärke
index_min = find(I_0 == min0); %Zeilen mit minimaler Stromstärke
index_min = index_min(1); % erste Zeile mit minimaler Stromstärke
E_max = E_we(index_max); %Potential beim Maximalstrom
E_min = E_we(index_min); %Potential beim Minimalstrom
Diff = E_max - E_min; %Abstand zwischen Peak-Potentialen
Verschiebung = E_min + Diff/2; %Redoxpotential

%% Zweites Signal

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

%% Abbildung erstellen
figure(4);
clf;
set(groot, 'DefaultTextInterpreter', 'LaTeX');
set(groot, 'DefaultAxesTickLabelInterpreter', 'LaTeX');
set(groot, 'DefaultAxesFontName', 'LaTeX');
set(groot, 'DefaultLegendInterpreter', 'LaTeX');
hold on
plot(E_we,I); 
%plot(E_we_3-0.515,I_3); 

% plot(E_we_7-0.575, I_7);
% plot(E_we_Fc, I_Fc);
hold off
%set(gca, 'XDir','reverse')
%set(gca, 'YDir', 'reverse')
%legend('full scan', 'background');
% legend('full Scan', 'part Scan');
legend('part Scan');
% legend(sprintf('$E_{1/2,1}$ = %.3f V, $E_{1/2,2}$ = %.3f V', ...
%     Verschiebung, Verschiebung1));
legend('Location','southeast');
xlabel('Potential / V vs. Fc/$\mathrm{Fc^+}$');
ylabel('Current / A');
ax = gca;
ax.FontSize = 11;
xlim(ax, [-0.79161353 1.29957]);
legend boxoff
pbaspect([3 2 1])
box on
set(gcf,'units', 'centimeter','Position',[0 0 12 8]);
% exportgraphics(gcf,'partScan_Oxidation_part_FcCorrected_10mVs.pdf');
% saveas(gcf, 'partScan_Oxidation_part_FcCorrected_10mVs', 'svg');
% saveas(gcf, 'partScan_Oxidation_part_FcCorrected_10mVs', 'png');


