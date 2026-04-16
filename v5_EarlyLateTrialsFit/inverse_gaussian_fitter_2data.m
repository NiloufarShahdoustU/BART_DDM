function [pd1, pd2] = inverse_gaussian_fitter_2data(orangebankedITs, yellowbankedITs, foldername, filename)


% PAY ATTENTION: here by orangeBanked, we mean early yellow, and by yellow
% banked we mean late yellow

% Force all inputs to be column vectors
orangebankedITs = orangebankedITs(:);
yellowbankedITs = yellowbankedITs(:);

% Prepare figure
clf;
hold on;
LegHandles = []; LegText = {};

% Add title to the figure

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
set(hLine,'FaceColor','none','EdgeColor','blue',... % Orange color
    'LineStyle','-', 'LineWidth',1);
xlabel('Data');
ylabel('Density')
LegHandles(end+1) = hLine;
LegText{end+1} = ['early yellow banked ITs, number of samples = ' num2str(length(orangebankedITs))];

% --- Plot data originally in dataset "yellowbankedITs data"
[CdfF,CdfX] = ecdf(yellowbankedITs,'Function','cdf');  % compute empirical cdf
BinInfo.rule = 5;
BinInfo.width = 0.25;
BinInfo.placementRule = 1;
[~,BinEdge] = internal.stats.histbins(yellowbankedITs,[],[],BinInfo,CdfF,CdfX);
[BinHeight,BinCenter] = ecdfhist(CdfF,CdfX,'edges',BinEdge);
hLine = bar(BinCenter,BinHeight,'hist');
set(hLine,'FaceColor','none','EdgeColor','green',... % Darker yellow color
    'LineStyle','-', 'LineWidth',1);
xlabel('Data');
ylabel('Density')
LegHandles(end+1) = hLine;
LegText{end+1} = ['late yellow banked ITs, number of samples = ' num2str(length(yellowbankedITs))];

% Create grid where function will be computed
XLim = get(gca,'XLim');
XLim = XLim + [-1 1] * 0.01 * diff(XLim);
XGrid = linspace(XLim(1),XLim(2),100);


% --- Create fit "fit 1"

% Fit this distribution to get parameter values

pd1 = fitdist(orangebankedITs, 'inverse gaussian');
YPlot = pdf(pd1,XGrid);
hLine = plot(XGrid,YPlot,'Color','blue',... % Orange color
    'LineStyle','-', 'LineWidth',2,...
    'Marker','none', 'MarkerSize',6);
LegHandles(end+1) = hLine;
LegText{end+1} = 'fit 1';

% --- Create fit "fit 2"

pd2 = fitdist(yellowbankedITs, 'inverse gaussian');
YPlot = pdf(pd2,XGrid);
hLine = plot(XGrid,YPlot,'Color','green',... % Darker yellow color
    'LineStyle','-', 'LineWidth',2,...
    'Marker','none', 'MarkerSize',6);
LegHandles(end+1) = hLine;
LegText{end+1} = 'fit 2';

% Adjust figure
box on;
hold off;

% Create legend from accumulated handles and labels
hLegend = legend(LegHandles,LegText,'Orientation', 'vertical', 'FontSize', 9, 'Location', 'southoutside');
set(hLegend,'Interpreter','none');

% Save figure as PDF in the specified folder
if nargin > 3
    if ~exist(foldername, 'dir')
        mkdir(foldername);
    end
    saveas(gcf, fullfile(foldername, filename), 'pdf');
end

end
