function [pd1, pd2] = gamma_fit(orangebankedITs, yellowbankedITs, foldername, filename)
%GAMMA_FIT_WITH_SAVE    Fit gamma distributions to datasets and save the figure
%   [PD1, PD2] = GAMMA_FIT_WITH_SAVE(ORANGEBANKEDITS, YELLOWBANKEDITS, FOLDERNAME, FILENAME)
%   Fits gamma distributions to the provided datasets, creates a plot, and saves
%   the resulting figure as a PDF in the specified folder with the given filename. 
%   Returns the fitted probability distributions.
%
%   Inputs:
%   - orangebankedITs: Data for the first dataset
%   - yellowbankedITs: Data for the second dataset
%   - foldername: Name of the folder to save the PDF file
%   - filename: Name of the file to save the figure (e.g., 'figure.pdf')
%
%   Outputs:
%   - pd1: Fitted probability distribution for orangebankedITs
%   - pd2: Fitted probability distribution for yellowbankedITs

% This function was automatically generated on 28-Feb-2024 14:24:10

% Output fitted probablility distributions: PD1,PD2

% Force all inputs to be column vectors
orangebankedITs = orangebankedITs(:);
yellowbankedITs = yellowbankedITs(:);

% Prepare figure
clf;
hold on;
LegHandles = []; LegText = {};



% Write filename on top
text(0.5, 1.05, filename, 'FontSize', 12, 'FontWeight', 'bold', 'HorizontalAlignment', 'center', 'Units', 'normalized');

% --- Plot data originally in dataset "orangebankedITs data"
[CdfF,CdfX] = ecdf(orangebankedITs,'Function','cdf');  % compute empirical cdf
BinInfo.rule = 5;
BinInfo.width = 0.25;
BinInfo.placementRule = 1;
[~,BinEdge] = internal.stats.histbins(orangebankedITs,[],[],BinInfo,CdfF,CdfX);
[BinHeight,BinCenter] = ecdfhist(CdfF,CdfX,'edges',BinEdge);
hLine = bar(BinCenter,BinHeight,'hist');
set(hLine,'FaceColor','none','EdgeColor',[1 0.647 0],... % Orange color
    'LineStyle','-', 'LineWidth',1);
xlabel('Data');
ylabel('Density')
LegHandles(end+1) = hLine;
LegText{end+1} = 'orangebankedITs data';

% --- Plot data originally in dataset "yellowbankedITs data"
[CdfF,CdfX] = ecdf(yellowbankedITs,'Function','cdf');  % compute empirical cdf
BinInfo.rule = 5;
BinInfo.width = 0.25;
BinInfo.placementRule = 1;
[~,BinEdge] = internal.stats.histbins(yellowbankedITs,[],[],BinInfo,CdfF,CdfX);
[BinHeight,BinCenter] = ecdfhist(CdfF,CdfX,'edges',BinEdge);
hLine = bar(BinCenter,BinHeight,'hist');
set(hLine,'FaceColor','none','EdgeColor',[0.839 0.827 0.008],... % Darker yellow color
    'LineStyle','-', 'LineWidth',1);
xlabel('Data');
ylabel('Density')
LegHandles(end+1) = hLine;
LegText{end+1} = 'yellowbankedITs data';

% Create grid where function will be computed
XLim = get(gca,'XLim');
XLim = XLim + [-1 1] * 0.01 * diff(XLim);
XGrid = linspace(XLim(1),XLim(2),100);

% --- Create fit "fit 1"
pd1 = fitdist(orangebankedITs, 'gamma');
YPlot = pdf(pd1,XGrid);
hLine = plot(XGrid,YPlot,'Color',[1 0.647 0],... % Orange color
    'LineStyle','-', 'LineWidth',2,...
    'Marker','none', 'MarkerSize',6);
LegHandles(end+1) = hLine;
LegText{end+1} = 'fit 1';

% --- Create fit "fit 2"
pd2 = fitdist(yellowbankedITs, 'gamma');
YPlot = pdf(pd2,XGrid);
hLine = plot(XGrid,YPlot,'Color',[0.839 0.827 0.008],... % Darker yellow color
    'LineStyle','-', 'LineWidth',2,...
    'Marker','none', 'MarkerSize',6);
LegHandles(end+1) = hLine;
LegText{end+1} = 'fit 2';

% Adjust figure
box on;
hold off;

% Create legend from accumulated handles and labels
hLegend = legend(LegHandles,LegText,'Orientation', 'vertical', 'FontSize', 9, 'Location', 'northeast');
set(hLegend,'Interpreter','none');

% Save figure as PDF in the specified folder
if nargin > 3
    if ~exist(foldername, 'dir')
        mkdir(foldername);
    end
    saveas(gcf, fullfile(foldername, filename), 'pdf');
end

end
