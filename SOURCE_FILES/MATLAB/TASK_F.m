%% Comparison Graphs/Plots (Without Integral LFC, With Integral LFC)
figure;

plot(df_uncontrolled.Time, ...
     df_uncontrolled.Data, ...
     'LineWidth',1.5);

hold on;

plot(df_controlled.Time, ...
     df_controlled.Data, ...
     'LineWidth',1.5);

grid on;

xlabel('Time (s)');
ylabel('Frequency Deviation, \Deltaf (Hz)');
title('Comparison of Uncontrolled and Integral-Controlled LFC');

legend('Without Integral LFC', ...
       'With Integral LFC', ...
       'Location','best');

yline(0,'--');

%% %% Comparison Table (Without Integral LFC, With Integral LFC)

%% System parameters
f0 = 60;          % Nominal system frequency, Hz
tStep = 1;        % Time at which load disturbance is applied, s

%% Saved responses
responses = {df_uncontrolled, df_controlled};

caseNames = ["Without Integral LFC"; "With Integral LFC"];

N = length(responses);

%% Preallocate arrays
MaxFreqDeviation_Hz = zeros(N,1);
SSFreqDeviation_Hz  = zeros(N,1);
SSError_Hz          = zeros(N,1);
SettlingTime_s      = zeros(N,1);
FinalFrequency_Hz   = zeros(N,1);

% Optional useful information
Nadir_Hz            = zeros(N,1);
NadirTime_s         = zeros(N,1);
SettlingTolerance_Hz = zeros(N,1);

%% ============================================================
% ANALYSE BOTH RESPONSES
% ============================================================

for k = 1:N

    %% Extract time and frequency deviation
    t = responses{k}.Time;
    y = squeeze(responses{k}.Data);

    % Make sure vectors are columns
    t = t(:);
    y = y(:);

    %% Consider only data after load disturbance
    idx = t >= tStep;

    t_resp = t(idx);
    y_resp = y(idx);

    % Time measured from disturbance instant
    tau = t_resp - tStep;

    %% --------------------------------------------------------
    % 1. MAXIMUM FREQUENCY DEVIATION
    %
    % Magnitude of largest deviation from nominal frequency
    % ---------------------------------------------------------
    MaxFreqDeviation_Hz(k) = max(abs(y_resp));

    %% Also calculate frequency nadir
    [Nadir_Hz(k), idxNadir] = min(y_resp);

    NadirTime_s(k) = tau(idxNadir);

    %% --------------------------------------------------------
    % 2. STEADY-STATE FREQUENCY DEVIATION
    %
    % Average the final 10% of simulation data
    % ---------------------------------------------------------
    nPoints = length(y_resp);

    ssStart = max(1, round(0.90*nPoints));

    df_ss = mean(y_resp(ssStart:end));

    SSFreqDeviation_Hz(k) = df_ss;

    %% --------------------------------------------------------
    % 3. STEADY-STATE ERROR
    %
    % Desired frequency deviation = 0 Hz
    % ---------------------------------------------------------
    SSError_Hz(k) = abs(df_ss);

    %% --------------------------------------------------------
    % 4. FINAL SYSTEM FREQUENCY
    %
    % Actual frequency = nominal frequency + frequency deviation
    % ---------------------------------------------------------
    FinalFrequency_Hz(k) = f0 + df_ss;

    %% --------------------------------------------------------
    % 5. SETTLING TIME
    %
    % A common 2% criterion is used.
    %
    % The settling band is centred around the measured
    % steady-state frequency deviation.
    %
    % Band width = 2% of maximum transient excursion from
    % steady state.
    % ---------------------------------------------------------

    transientExcursion = max(abs(y_resp - df_ss));

    tolerance = max(0.02*transientExcursion, 0.001);

    SettlingTolerance_Hz(k) = tolerance;

    % Find samples outside settling band
    outsideBand = find(abs(y_resp - df_ss) > tolerance);

    if isempty(outsideBand)

        SettlingTime_s(k) = 0;

    elseif outsideBand(end) < length(tau)

        % First sample after the final band violation
        SettlingTime_s(k) = tau(outsideBand(end)+1);

    else

        % Response did not settle during simulation period
        SettlingTime_s(k) = NaN;

    end

    %% --------------------------------------------------------
    % PRINT RESULTS
    % ---------------------------------------------------------

    fprintf('\n==============================================\n');
    fprintf('%s\n', caseNames(k));
    fprintf('==============================================\n');

    fprintf('Maximum frequency deviation = %.5f Hz\n', ...
        MaxFreqDeviation_Hz(k));

    fprintf('Frequency nadir             = %.5f Hz\n', ...
        Nadir_Hz(k));

    fprintf('Nadir time                  = %.4f s after disturbance\n', ...
        NadirTime_s(k));

    fprintf('Steady-state deviation      = %.6f Hz\n', ...
        SSFreqDeviation_Hz(k));

    fprintf('Steady-state error          = %.6f Hz\n', ...
        SSError_Hz(k));

    fprintf('Settling time               = %.4f s\n', ...
        SettlingTime_s(k));

    fprintf('Final system frequency      = %.6f Hz\n', ...
        FinalFrequency_Hz(k));

    fprintf('Settling tolerance          = +/- %.6f Hz\n', ...
        SettlingTolerance_Hz(k));

end

%% ============================================================
% CREATE FINAL ASSIGNMENT COMPARISON TABLE
% ============================================================

ComparisonTable = table( ...
    caseNames, ...
    MaxFreqDeviation_Hz, ...
    SSFreqDeviation_Hz, ...
    SSError_Hz, ...
    SettlingTime_s, ...
    FinalFrequency_Hz, ...
    'VariableNames', { ...
    'System', ...
    'Maximum_Frequency_Deviation_Hz', ...
    'Steady_State_Frequency_Deviation_Hz', ...
    'Steady_State_Error_Hz', ...
    'Settling_Time_s', ...
    'Final_Frequency_Hz' ...
    });

disp(' ');
disp('==============================================================');
disp('          UNCONTROLLED vs INTEGRAL LFC COMPARISON');
disp('==============================================================');

disp(ComparisonTable);

%% ******* LOWE W.N.D.