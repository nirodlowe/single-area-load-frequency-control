
%% Manual Steady-State Analysis

df_ss_pu = -dPL/(D + 1/R);

df_ss_Hz = df_ss_pu*f0;

f_final = f0 + df_ss_Hz;

fprintf('Steady-state frequency deviation = %.6f pu\n',df_ss_pu);
fprintf('Steady-state frequency deviation = %.4f Hz\n',df_ss_Hz);
fprintf('Final system frequency = %.4f Hz\n',f_final);

%% ******* LOWE W.N.D.