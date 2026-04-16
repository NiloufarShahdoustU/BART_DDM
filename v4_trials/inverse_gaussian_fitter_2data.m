function [pd1, pd2] = inverse_gaussian_fitter_2data(orangebankedITs, yellowbankedITs, foldername, filename, orangeBankedITsEarly, orangeBankedITsLate, yellowBankedITsEarly, yellowBankedITsLate)
%INVERSE_GAUSSIAN_FITTER_2DATA Fits inverse gaussian distributions to datasets and save the figure
%   [PD1, PD2] = INVERSE_GAUSSIAN_FITTER_2DATA(ORANGEBANKEDITS, YELLOWBANKEDITS, FOLDERNAME, FILENAME)
%   Fits inverse gaussian distributions to the provided datasets and saves
%   the resulting figure as a PDF in the specified folder with the given filename. 
%   Returns the fitted probability distributions.

% Force all inputs to be column vectors
orangebankedITs = orangebankedITs(:);
yellowbankedITs = yellowbankedITs(:);

% Prepare figure
figure('Position',[100 100 800 500], 'Visible','off'); % Make the figure as big as possible

% Plot for orangebankedITs
subplot(2,1,1);
hold on;

[CdfF,CdfX] = ecdf(orangebankedITs,'Function','cdf'); % compute empirical cdf
BinInfo.rule = 5;
BinInfo.width = 0.25;
BinInfo.placementRule = 1;
[~,BinEdge] = internal.stats.histbins(orangebankedITs,[],[],BinInfo,CdfF,CdfX);
[BinHeight,BinCenter] = ecdfhist(CdfF,CdfX,'edges',BinEdge);
hLine = bar(BinCenter,BinHeight,'hist');
set(hLine,'FaceColor','none','EdgeColor',[1 0.647 0],'LineStyle','-', 'LineWidth',1);
xlabel('Data');
ylabel('Density');

% Fit and plot the distribution for orangebankedITs
pd1 = fitdist(orangebankedITs, 'InverseGaussian');
XLim = get(gca,'XLim');
XGrid = linspace(XLim(1),XLim(2),100);
YPlot = pdf(pd1,XGrid);
plot(XGrid,YPlot,'Color',[1 0.647 0],'LineStyle','-', 'LineWidth',2);
hold off;

% Plot for yellowbankedITs
subplot(2,1,2);
hold on;

[CdfF,CdfX] = ecdf(yellowbankedITs,'Function','cdf'); % compute empirical cdf
[~,BinEdge] = internal.stats.histbins(yellowbankedITs,[],[],BinInfo,CdfF,CdfX);
[BinHeight,BinCenter] = ecdfhist(CdfF,CdfX,'edges',BinEdge);
hLine = bar(BinCenter,BinHeight,'hist');
set(hLine,'FaceColor','none','EdgeColor',[0.839 0.827 0.008],'LineStyle','-', 'LineWidth',1);
xlabel('Data');
ylabel('Density');

% Fit and plot the distribution for yellowbankedITs
pd2 = fitdist(yellowbankedITs, 'InverseGaussian');
XLim = get(gca,'XLim'); % Recalculate XLim based on the current subplot
XGrid = linspace(XLim(1),XLim(2),100); % Recalculate XGrid for pd2
YPlot = pdf(pd2,XGrid);
plot(XGrid,YPlot,'Color',[0.839 0.827 0.008],'LineStyle','-', 'LineWidth',2);
hold off;

% Calculate a common maximum height for annotations, adjusted based on both subplots
subplot(2,1,1); % Switch back to the first subplot for orangebankedITs to add annotations
commonMaxHeight = max([max(BinHeight), max(ecdfhist(ecdf(yellowbankedITs,'Function','cdf'),CdfX,'edges',BinEdge))]) * 1.1;
hold on;
plot(orangeBankedITsEarly, repmat(commonMaxHeight, length(orangeBankedITsEarly), 1), 'o', 'Color', [1 0.647 0], 'MarkerFaceColor', 'blue', 'MarkerSize', 8);
plot(orangeBankedITsLate, repmat(commonMaxHeight, length(orangeBankedITsLate), 1), 's', 'Color', [1 0.647 0], 'MarkerFaceColor', 'green', 'MarkerSize', 8);
hold off;

% Add annotations to the second subplot for yellowbankedITs
subplot(2,1,2);
hold on;
plot(yellowBankedITsEarly, repmat(commonMaxHeight, length(yellowBankedITsEarly), 1), 'o', 'Color', [0.839 0.827 0.008], 'MarkerFaceColor', 'blue', 'MarkerSize', 8);
plot(yellowBankedITsLate, repmat(commonMaxHeight, length(yellowBankedITsLate), 1), 's', 'Color', [0.839 0.827 0.008], 'MarkerFaceColor', 'green', 'MarkerSize', 8);
hold off;

% Add legends
legend(subplot(2,1,1),'Data',  'Fit', 'Early Trials', 'Late Trials','Location', 'eastoutside');
legend(subplot(2,1,2),'Data','Fit',  'Early Trials', 'Late Trials', 'Location', 'eastoutside');

% Add a whole figure title with filename
sgtitle(filename); % This adds a title to the entire figure

% Save figure as PDF
if nargin > 3
    if ~exist(foldername, 'dir')
        mkdir(foldername);
    end
    saveas(gcf, fullfile(foldername, filename), 'pdf');
    close(gcf); % Close the figure
end

end
