%% Verify controlled transfer function in MATLAB

Ki = 7;

G_controlled = minreal( ...
    -Gp/(1 + Gg*Gt*Gp*(1/R + Ki/s)) ...
    )

%% Simulate controlled response

t = 0:0.001:40;          % Simulation time
dPL = 0.2;               % 50 MW / 250 MW = 0.2 pu
f0 = 60;                 % Nominal frequency, Hz

% Frequency deviation response in pu
df_pu = step(dPL*G_controlled, t);

% Convert pu frequency deviation to Hz
df_Hz = f0 * df_pu;

%% 1. Maximum negative frequency deviation / frequency nadir

[minDeviation, indexMin] = min(df_Hz);

timeNadir = t(indexMin);

fprintf('\n--- CONTROLLED SYSTEM: Ki = %.2f ---\n', Ki);
fprintf('Maximum negative frequency deviation = %.4f Hz\n', ...
        minDeviation);
fprintf('Frequency nadir occurs at t = %.4f s\n', ...
        timeNadir);


%% 2. Steady-state frequency deviation

N = length(df_Hz);

% Average last 10%% of response
ssStart = round(0.9*N);

df_ss_sim = mean(df_Hz(ssStart:end));

fprintf('Steady-state frequency deviation = %.6f Hz\n', ...
        df_ss_sim);


%% 3. Final system frequency

finalFrequency = f0 + df_ss_sim;

fprintf('Final system frequency = %.6f Hz\n', ...
        finalFrequency);


%% 4. Steady-state error

steadyStateError = abs(df_ss_sim);

fprintf('Steady-state error = %.6f Hz\n', ...
        steadyStateError);


%% 5. Settling time - 2%% of maximum transient excursion

% Maximum magnitude of transient frequency deviation
peakExcursion = max(abs(df_Hz));

% 2%% settling band around zero
settlingTolerance = 0.02 * peakExcursion;

% Since controlled steady-state deviation should be approximately zero,
% check whether response is outside +/- settlingTolerance
outsideBand = abs(df_Hz - df_ss_sim) > settlingTolerance;

% Last sample outside the settling band
lastOutside = find(outsideBand, 1, 'last');

if isempty(lastOutside)

    settlingTime = 0;

elseif lastOutside < length(t)

    settlingTime = t(lastOutside + 1);

else

    settlingTime = NaN;

end

if isnan(settlingTime)

    fprintf('System did not settle within simulation time.\n');

else

    fprintf('Settling time (2%% criterion) = %.4f s\n', ...
            settlingTime);

end


%% 6. Positive overshoot during recovery

[maxDeviation, indexMax] = max(df_Hz);

timeOvershoot = t(indexMax);

fprintf('Maximum positive overshoot = %.4f Hz\n', ...
        maxDeviation);
fprintf('Positive overshoot occurs at t = %.4f s\n', ...
        timeOvershoot);

%% ******* LOWE W.N.D.