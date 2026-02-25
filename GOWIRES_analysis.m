
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Script for applying GOWIRES_V1
% BACKGROUND
% This script:
%   1) Reads the data set (.xlsx)
%   2) Selects a turbine by its full_id
%   3) Chooses a global climate model / SSP scenario (or the historical period)
%   4) Plots the Weibull PDF and computes
%        – mean wind speed WS
%        – mean wind‑power density WPD
%   Historical period (1989‑2018) uses the columns `WSM` and `WPD`.
%   Future periods (2030‑2059) use the Weibull scale `c` and shape `k` together with the air‑density column `AD`.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

clear; close all; clc

%% USER SETTINGS PART1 (!!!!!!!!!!!!!edit this block!!!!!!!!!!!!!!)

% --------------------------------------------------------------------
% 1) Location of the data files
% --------------------------------------------------------------------
datasetName = 'GOWIRES_V1';  % dataset name without extension (EDIT HERE)
dataFolder  = ''; % (EDIT HERE)


%% 1) READ THE DATASET 

excelFile = fullfile(dataFolder, [datasetName '.xlsx']);

fprintf('Reading data from %s ...\n',excelFile);
T = readtable(excelFile,'PreserveVariableNames',true);

fprintf('Dataset contains %d rows and %d columns.\n',height(T),width(T));

%% USER SETTINGS PART2 (!!!!!!!!!!!!!edit this block!!!!!!!!!!!!!!)

% --------------------------------------------------------------------
% 2) Select the wind turbine by its full_id – e.g.  n1143993935
% --------------------------------------------------------------------
fullID = 'n1143993935';          % <-- (EDIT HERE)
% --------------------------------------------------------------------
% 3) Choose the period / scenario
%    1 = Historical (1989‑2018)
%    2 = Future SSP245 (2030‑2059)
%    3 = Future SSP585 (2030‑2059)
% --------------------------------------------------------------------
scenarioChoice = 3;              % <-- 1, 2 or 3 (EDIT HERE)
% --------------------------------------------------------------------
% 4) If a future scenario (2 or 3) is selected, specify the climate
%    model you want to use.  After the data are loaded the script will
%    list the available models; replace the placeholder below with the
%    exact model name (e.g. 'ACCESS-CM2').  Leave empty for the
%    historical case.
% --------------------------------------------------------------------
chosenModel = 'ACCESS-CM2';         % <-- e.g. 'ACCESS-CM2' (EDIT HERE)


%% 2) SELECT Wind TURBINE BY full_id  (NO edits needed)

rowIdx = find(strcmp(T.full_id,fullID),1);   % case‑sensitive match

if isempty(rowIdx)
    error('full_id "%s" not found in the dataset.',fullID);
end
site = T(rowIdx,:);   % one‑row table for the selected turbine

fprintf('\n--- Selected turbine -------------------------------------------\n');
fprintf('full_id   : %s\n',site.full_id{1});
fprintf('latitude  : %.5f°\n',site.latitude);
fprintf('longitude : %.5f°\n',site.longitude);
fprintf('country   : %s\n',site.country{1});
fprintf('elevation : %g m\n',site.elevation);
fprintf('-----------------------------------------------------------------\n');

%% 3) GET WEIBULL PARAMETERS (no edits needed)

switch scenarioChoice
    case 1   % ---------- Historical ----------
        % Historical period (1989‑2018).
        scale_c      = site.wb_c_hist;   % c = scale
        shape_k      = site.wb_k_hist;   % k = shape
        periodLabel  = '1989‑2018';
        scenarioLabel = 'Historical';
        
    case {2,3}   % ----- Future SSP ----------
        % Determine which SSP we are dealing with
        if scenarioChoice == 2
            ssp = 'SSP245';
        else
            ssp = 'SSP585';
        end
        periodLabel  = '2030‑2059';
        scenarioLabel = sprintf('Future %s',ssp);
        
        % If the user did not supply a model, show what is available
        if isempty(chosenModel)
            patternC = sprintf('weibull_c_%s_',ssp);
            varNames = T.Properties.VariableNames;
            modelList = {};
            for v = varNames
                vn = v{1};
                if startsWith(vn,patternC)
                    modelList{end+1} = erase(vn,patternC);
                end
            end
            modelList = sort(modelList);
            fprintf('\nAvailable climate models for %s:\n',ssp);
            for i = 1:numel(modelList)
                fprintf('  %d) %s\n', i, modelList{i});
            end
            error('No model selected. Edit ''chosenModel'' in the USER SETTINGS block.');
        end
        
        % Build the exact column names and fetch the parameters
        colC = sprintf('weibull_c_%s_%s',ssp,chosenModel);   % c = scale
        colK = sprintf('weibull_k_%s_%s',ssp,chosenModel);   % k = shape
        if ~ismember(colC,T.Properties.VariableNames) || ~ismember(colK,T.Properties.VariableNames)
            error('Model ''%s'' does not exist for %s.',chosenModel,ssp);
        end
        scale_c = site.(colC);
        shape_k = site.(colK);
        scenarioLabel = sprintf('%s – %s',ssp,chosenModel);
        
    otherwise
        error('Invalid scenarioChoice – must be 1, 2 or 3.');
end

fprintf('\nUsing Weibull parameters for %s (%s):\n',scenarioLabel,periodLabel);
fprintf('   Scale (c) = %.4f\n',scale_c);
fprintf('   Shape (k) = %.4f\n',shape_k);

%% 4) AIR DENSITY (NO edits needed)

if ismember('AD',site.Properties.VariableNames)
    rho = site.AD;                 % air density [kg m⁻³]
    fprintf('Air density takes AD: %.3f kg/m³\n',rho);
else
    error('Column ''AD'' (air densty) not found in the dataset.');
end

%% 5) CALCULATE MEAN VALUES (NO edits needed)

% Wind‑speed vctor for the PDF (0 … 3·c captures >99 % of the distribution)
v   = linspace(0,3*scale_c,500);
pdf = (shape_k/scale_c) .* (v/scale_c).^(shape_k-1) .* exp(-(v/scale_c).^shape_k);

if scenarioChoice == 1
    % ----- Historical period – use the values already stored ----------
    if ismember('WSM',site.Properties.VariableNames) && ismember('WPD',site.Properties.VariableNames)
        meanWind  = site.WSM;   % mean wind speed [m/s] from column WSM
        meanPower = site.WPD;   % mean power density [W/m²] from column WPD
        fprintf('Using historic mean wind speed from column WSM: %.3f m/s\n',meanWind);
        fprintf('Using historic mean power density from column WPD: %.2f W/m²\n',meanPower);
    else
        error('Columns ''WSM'' and/or ''WPD'' not found – cannot retrieve historic moments.');
    end
else
    % ----- Future scenarios – compute analytically -----------------------
    meanWind  = scale_c * gamma(1 + 1/shape_k);               % [m/s]
    meanPower = 0.5 * rho * scale_c^3 * gamma(1 + 3/shape_k); % [W/m²]
end

%% 6) PLOTTING (NO edits needed)

figure('Name','Weibull PDF','NumberTitle','off');
plot(v,pdf,'LineWidth',3,'DisplayName','Weibull PDF');

xlabel('Wind speed (WS) [m/s]');          % column WS
ylabel('Probability density f(WS)');

title({sprintf('Site %s (%s)',site.full_id{1},site.country{1}),sprintf('Scenario: %s (%s)',scenarioLabel,periodLabel),sprintf('scale c = %.2f , shape k = %.2f',scale_c,shape_k)});

hold on;

yMean = interp1(v,pdf,meanWind,'linear','extrap');
plot([meanWind meanWind],[0 yMean],'--r','LineWidth',1.5,'DisplayName','Mean wind speed');
text(meanWind, yMean, sprintf('  \\langleWS\\rangle = %.2f m/s',meanWind),'VerticalAlignment','bottom','Color','r','FontSize',10);
legend('Location','best');
hold off;

%% 7) DISPLAY RESULTS (NO edits needed)

fprintf('\n--- Results for site %s (%s) -------------------------------\n',site.full_id{1},site.country{1});

fprintf('Period               : %s\n',periodLabel);

fprintf('Mean wind speed ⟨WS⟩ : %.3f m/s\n', meanWind);

fprintf('Mean power density ⟨WPD⟩: %.2f W/m² (using AD = %.2f kg/m³)\n', meanPower, rho);