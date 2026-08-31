%% Controller Sensitivity Study

% Ki = 3; 
% G_controlled = minreal( ...
%     -Gp/(1 + Gg*Gt*Gp*(1/R + Ki/s)) ...
%     )
%%
Ki = 7; 
G_controlled = minreal( ...
    -Gp/(1 + Gg*Gt*Gp*(1/R + Ki/s)) ...
    )
%% 
% Ki = 10; 
% G_controlled = minreal( ...
%     -Gp/(1 + Gg*Gt*Gp*(1/R + Ki/s)) ...
%     )
%% Comparison Graphs/Plots (Ki=3,7,10)
% figure;
% 
% plot(df_Ki3.Time,df_Ki3.Data,'LineWidth',1.4);
% hold on;
% 
% plot(df_Ki7.Time,df_Ki7.Data,'LineWidth',1.4);
% 
% plot(df_Ki10.Time,df_Ki10.Data,'LineWidth',1.4);
% 
% grid on;
% 
% xlabel('Time (s)');
% ylabel('Frequency Deviation, \Deltaf (Hz)');
% title('Effect of Integral Gain K_i on Frequency Response');
% 
% legend('K_i = 3','K_i = 7','K_i = 10','Location','best');
% 
% yline(0,'--');
% 
% %% Comparison Table (Ki=3,7,10)
% 
% f0 = 60;          % Nominal frequency, Hz
% tStep = 1;        % Time at which 50 MW disturbance is applied
% 
% %% Responses already saved from Simulink
% responses = {df_Ki3, df_Ki7, df_Ki10};
% 
% Ki_values = [3 7 10];
% 
% %% Preallocate result arrays
% N = length(Ki_values);
% 
% Nadir_Hz       = zeros(N,1);
% Overshoot_Hz   = zeros(N,1);
% SettlingTime_s = zeros(N,1);
% SS_Error_Hz    = zeros(N,1);
% FinalFreq_Hz   = zeros(N,1);
% ZeroCrossings  = zeros(N,1);
% 
% Oscillation = strings(N,1);
% 
% %% ============================================================
% %  ANALYSE EACH Ki RESPONSE
% % ============================================================
% 
% for k = 1:N
% 
%     %% Extract time and frequency-deviation data
%     t = responses{k}.Time;
%     y = squeeze(responses{k}.Data);
% 
%     %% Only consider response after disturbance
%     idx = t >= tStep;
% 
%     t_resp = t(idx);
%     y_resp = y(idx);
% 
%     % Time relative to disturbance instant
%     tau = t_resp - tStep;
% 
%     %% --------------------------------------------------------
%     % 1. FREQUENCY NADIR
%     % ---------------------------------------------------------
%     [Nadir_Hz(k), idxNadir] = min(y_resp);
% 
%     nadirTime = tau(idxNadir);
% 
%     %% --------------------------------------------------------
%     % 2. OVERSHOOT
%     %
%     % Positive frequency deviation occurring AFTER the nadir.
%     % If response never exceeds zero, overshoot = 0.
%     % ---------------------------------------------------------
%     y_afterNadir = y_resp(idxNadir:end);
% 
%     positivePeak = max(y_afterNadir);
% 
%     if positivePeak > 0
%         Overshoot_Hz(k) = positivePeak;
%     else
%         Overshoot_Hz(k) = 0;
%     end
% 
%     %% --------------------------------------------------------
%     % 3. STEADY-STATE FREQUENCY DEVIATION
%     %
%     % Average final 10% of the simulation.
%     % ---------------------------------------------------------
%     nPoints = length(y_resp);
% 
%     ssStart = max(1, round(0.90*nPoints));
% 
%     df_ss = mean(y_resp(ssStart:end));
% 
%     %% Steady-state error
%     SS_Error_Hz(k) = abs(df_ss);
% 
%     %% Final actual system frequency
%     FinalFreq_Hz(k) = f0 + df_ss;
% 
%     %% --------------------------------------------------------
%     % 4. SETTLING TIME
%     %
%     % Since controlled-system target is Delta f = 0,
%     % standard "2% of final value" cannot directly be used.
%     %
%     % Therefore:
%     % tolerance = 2% of maximum transient excursion.
%     %
%     % Minimum tolerance of 0.001 Hz prevents numerical noise
%     % from giving an unrealistic settling time.
%     % ---------------------------------------------------------
%     peakExcursion = max(abs(y_resp));
% 
%     tolerance = max(0.02*peakExcursion, 0.001);
% 
%     outsideBand = find(abs(y_resp) > tolerance);
% 
%     if isempty(outsideBand)
% 
%         SettlingTime_s(k) = 0;
% 
%     elseif outsideBand(end) < length(tau)
% 
%         SettlingTime_s(k) = tau(outsideBand(end)+1);
% 
%     else
% 
%         SettlingTime_s(k) = NaN;
% 
%     end
% 
%     %% --------------------------------------------------------
%     % 5. OSCILLATION
%     %
%     % Count zero crossings after frequency nadir.
%     % ---------------------------------------------------------
%     yOsc = y_resp(idxNadir:end);
% 
%     % Ignore tiny numerical noise around zero
%     noiseBand = max(0.001, 0.002*peakExcursion);
% 
%     yClean = yOsc;
% 
%     yClean(abs(yClean) < noiseBand) = 0;
% 
%     % Remove exact zeros for zero-crossing calculation
%     yNonZero = yClean(yClean ~= 0);
% 
%     if length(yNonZero) >= 2
% 
%         ZeroCrossings(k) = ...
%             sum(yNonZero(1:end-1).*yNonZero(2:end) < 0);
% 
%     else
% 
%         ZeroCrossings(k) = 0;
% 
%     end
% 
%     %% Qualitative oscillation classification
%     if ZeroCrossings(k) <= 1
% 
%         Oscillation(k) = "Low";
% 
%     elseif ZeroCrossings(k) <= 3
% 
%         Oscillation(k) = "Moderate";
% 
%     else
% 
%         Oscillation(k) = "High";
% 
%     end
% 
%     %% Print additional information
%     fprintf('\n========================================\n');
%     fprintf('Ki = %.1f\n', Ki_values(k));
%     fprintf('========================================\n');
% 
%     fprintf('Frequency nadir       = %.5f Hz\n', ...
%         Nadir_Hz(k));
% 
%     fprintf('Nadir time            = %.4f s after disturbance\n', ...
%         nadirTime);
% 
%     fprintf('Overshoot              = %.5f Hz\n', ...
%         Overshoot_Hz(k));
% 
%     fprintf('Settling time          = %.4f s\n', ...
%         SettlingTime_s(k));
% 
%     fprintf('Steady-state error     = %.6f Hz\n', ...
%         SS_Error_Hz(k));
% 
%     fprintf('Final frequency        = %.5f Hz\n', ...
%         FinalFreq_Hz(k));
% 
%     fprintf('Zero crossings         = %d\n', ...
%         ZeroCrossings(k));
% 
%     fprintf('Oscillation            = %s\n', ...
%         Oscillation(k));
% 
%     fprintf('Settling tolerance     = +/- %.5f Hz\n', ...
%         tolerance);
% 
% end
% 
% 
% %% ============================================================
% % CREATE FINAL COMPARISON TABLE
% % ============================================================
% 
% Results = table( ...
%     Ki_values', ...
%     Nadir_Hz, ...
%     Overshoot_Hz, ...
%     SettlingTime_s, ...
%     Oscillation, ...
%     ZeroCrossings, ...
%     SS_Error_Hz, ...
%     FinalFreq_Hz, ...
%     'VariableNames', { ...
%     'Ki', ...
%     'Frequency_Nadir_Hz', ...
%     'Overshoot_Hz', ...
%     'Settling_Time_s', ...
%     'Oscillation', ...
%     'Zero_Crossings', ...
%     'Steady_State_Error_Hz', ...
%     'Final_Frequency_Hz' ...
%     });
% 
% disp(' ');
% disp('=============================================');
% disp('       Ki SENSITIVITY ANALYSIS RESULTS');
% disp('=============================================');
% 
% disp(Results);

%% ******* LOWE W.N.D.
