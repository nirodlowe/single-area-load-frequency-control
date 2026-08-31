
%% Governor model

s = tf('s');

Gg = 1/(Tg*s + 1)

%% Turbine model

Gt = 1/(Tt*s + 1)

%% Generator-load model

Gp = 1/(2*H*s + D)

%% Governor droop gain

droopGain = 1/R

%% Verify the overall uncontrolled transfer function in MATLAB

G_uncontrolled = minreal( ...
    -Gp/(1 + Gg*Gt*Gp/R) ...
    )

%% ******* LOWE W.N.D.