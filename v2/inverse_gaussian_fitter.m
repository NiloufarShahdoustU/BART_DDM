function pd1 = inverse_gaussian_fitter(new_data, outputFileName)
%CREATEFIT Create plot of datasets and fits with output file name
%   PD1 = CREATEFIT(NEW_DATA, OUTPUTFILENAME)
%   Creates a plot, similar to the plot in the main distribution fitter
%   window, using the data that you provide as input. The figure is saved
%   as a PDF file with the name specified by OUTPUTFILENAME. You can
%   apply this function to the same data you used with distributionFitter
%   or with different data. You may want to edit the function to
%   customize the code and this help message.
%
%   Number of datasets:  1
%   Number of fits:  1
%
%   See also FITDIST.

% This function was automatically generated on 26-Feb-2024 13:00:35

% Output fitted probability distribution: PD1

% Data from dataset "new_data_1":
%    Y = new_data

% Force all inputs to be column vectors
new_data = new_data(:);

% Prepare figure
figure; % Create a new figure
clf; % Clear the current figure
hold on; % Retain plots
LegHandles = []; LegText = {};

% --- Plot data originally in dataset "new_data_1"
[CdfF,CdfX] = ecdf(new_data,'Function','cdf');  % compute empirical cdf
BinInfo.rule = 5;
BinInfo.width = 0.25;
BinInfo.placementRule = 1;
[~,BinEdge] = internal.stats.histbins(new_data,[],[],BinInfo,CdfF,CdfX);
[BinHeight,BinCenter] = ecdfhist(CdfF,CdfX,'edges',BinEdge);
hLine = bar(BinCenter,BinHeight,'hist');
set(hLine,'FaceColor','none','EdgeColor',[0.333333 0 0.666667],...
    'LineStyle','-', 'LineWidth',1);
xlabel('Data');
ylabel('Density')
LegHandles(end+1) = hLine;
LegText{end+1} = 'new_data_1';

% Create grid where function will be computed
XLim = get(gca,'XLim');
XLim = XLim + [-1 1] * 0.01 * diff(XLim);
XGrid = linspace(XLim(1),XLim(2),100);

% Fit distribution to data
pd1 = fitdist(new_data, 'InverseGaussian');
YPlot = pdf(pd1,XGrid);
hLine = plot(XGrid,YPlot,'Color',[1 0 0],...
    'LineStyle','-', 'LineWidth',2,...
    'Marker','none', 'MarkerSize',6);
LegHandles(end+1) = hLine;
LegText{end+1} = 'inverse_gaussian_fit';

% Adjust figure
box on;
hold off;

% Create legend from accumulated handles and labels
hLegend = legend(LegHandles,LegText,'Orientation', 'vertical', 'FontSize', 9, 'Location', 'northeast');
set(hLegend,'Interpreter','none');

% Save figure to a PDF file
fig = gcf; % Get the current figure handle
fig.PaperPositionMode = 'auto'; % Set the paper position mode to auto
fig_pos = fig.PaperPosition; % Get the figure position
fig.PaperSize = [fig_pos(3) fig_pos(4)]; % Set the paper size to match the figure size
print(fig, outputFileName, '-dpdf') % Save the figure as a PDF using the specified output file name
end
