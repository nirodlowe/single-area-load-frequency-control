clear;
clc;
close all;

%% Single-Area Load Frequency Control Parameters

Tg = 0.2;          % Governor time constant, s
Tt = 0.5;          % Turbine time constant, s
H  = 5;            % Generator inertia constant, s
D  = 0.8;          % Load-frequency coefficient, pu
R  = 0.05;         % Governor speed regulation, pu

Prated = 250;      % Rated power, MW
f0     = 60;       % Nominal frequency, Hz

dPL_MW = 50;               % Load increase, MW
dPL    = dPL_MW/Prated;     % Load disturbance in pu

Ki = 7;             % Initial integral gain
tStep = 1;          % Disturbance applied at 1 s

disp(['Load disturbance = ', num2str(dPL), ' pu']);

%% ******* LOWE W.N.D.