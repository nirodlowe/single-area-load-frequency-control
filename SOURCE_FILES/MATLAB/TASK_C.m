%% Determine maximum frequency deviation

t = out.df_Hz.Time;
y = out.df_Hz.Data;

idx = t >= tStep;

t2 = t(idx);
y2 = y(idx);

[minDeviation, indexMin] = min(y2);
timeNadirAbsolute = t2(indexMin);
timeToNadir = timeNadirAbsolute - tStep;

fprintf('Maximum negative frequency deviation = %.4f Hz\n', minDeviation);
fprintf('Time to frequency nadir = %.4f s\n', timeToNadir);


%% Determine steady-state frequency deviation

N = length(y2);

ssStart = round(0.9*N);

df_ss_sim = mean(y2(ssStart:end));

fprintf('Simulated steady-state deviation = %.4f Hz\n', df_ss_sim);


%% Final frequency

finalFrequency = f0 + df_ss_sim;

fprintf('Final system frequency = %.4f Hz\n', finalFrequency);


%% Determine settling time (2% criterion)

settlingTolerance = 0.02 * abs(df_ss_sim);

upperLimit = df_ss_sim + settlingTolerance;
lowerLimit = df_ss_sim - settlingTolerance;

outsideBand = (y2 > upperLimit) | (y2 < lowerLimit);

lastOutside = find(outsideBand, 1, 'last');

if isempty(lastOutside)

    settlingTime = 0;

elseif lastOutside < length(t2)

    settlingTimeAbsolute = t2(lastOutside + 1);

    % Settling time measured from occurrence of load disturbance
    settlingTime = settlingTimeAbsolute - tStep;

else

    settlingTime = NaN;

end

if isnan(settlingTime)

    fprintf('System did not settle within the simulation time.\n');

else

    fprintf('Settling time (2%% criterion) = %.4f s\n', settlingTime);

end

%% ******* LOWE W.N.D.