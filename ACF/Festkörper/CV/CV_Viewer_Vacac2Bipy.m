function CV_Viewer()

clc
close all

%% ===== Ordner auswählen =====
folderPath = uigetdir(pwd, 'Select folder with CV files');
if folderPath == 0
    return
end

%% ===== Alle .cv.dat Dateien finden =====
files = dir(fullfile(folderPath, '*.txt'));

if isempty(files)
    error('No .cv.dat files found in selected folder.');
end

numFiles = length(files);
currentIndex = 1;

%% ===== Figure erstellen =====
fig = figure('Name','CV Viewer',...
             'NumberTitle','off',...
             'Units','normalized',...
             'Position',[0.2 0.2 0.6 0.6]);

ax = axes(fig);
hold(ax,'on')
box(ax,'on')

%% ===== Buttons =====
uicontrol(fig,'Style','pushbutton',...
    'String','Previous',...
    'Units','normalized',...
    'Position',[0.25 0.02 0.2 0.05],...
    'Callback',@previousFile);

uicontrol(fig,'Style','pushbutton',...
    'String','Next',...
    'Units','normalized',...
    'Position',[0.55 0.02 0.2 0.05],...
    'Callback',@nextFile);

%% ===== Initial Plot =====
plotFile()

%% ===== Funktionen =====
    function plotFile()
        cla(ax)

        fileName = files(currentIndex).name;
        fullFile = fullfile(folderPath, fileName);

        data = readtable(fullFile);
        E = data{:,1};
        I = data{:,2};



        % Fc-Korrektur
        % E = E - 0.5725; %literatur
        E = E - 0.4006; %Selber bestimmt

        plot(ax, E, I, 'LineWidth', 1.2)

        xlabel(ax,'Potential / V vs. Fc/Fc^+')
        ylabel(ax,'Current / A')

        title(ax, fileName, 'Interpreter','none')

        ax.FontSize = 12;
        pbaspect(ax,[3 2 1])
    end

    function nextFile(~,~)
        currentIndex = currentIndex + 1;
        if currentIndex > numFiles
            currentIndex = 1;
        end
        plotFile()
    end

    function previousFile(~,~)
        currentIndex = currentIndex - 1;
        if currentIndex < 1
            currentIndex = numFiles;
        end
        plotFile()
    end

end