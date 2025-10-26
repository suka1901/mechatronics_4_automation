%% Parameters for Design PI Controller for DC-DC Converter
% 
% This file contains the parameters used by the model at simulation time.

% Copyright 2024 The MathWorks, Inc.

clc; clear; close all;

%% DC Motor Parameters
% Define motor parameters
R=1;      %[Ohm]
L=0.5;    %[H]
Kt=0.01;   %[N*m/Amp]
J=0.01;   %[Kg*m^2]
Ke=0.01;   %[V/(rad/s)]
b=0.1;     %[N.m.s/rad] motor viscous friction constant


% Define the desired performance specifications
Kp = 10;   % Proportional gain
Ki = 5;    % Integral gain
Kd = 3;    % Derivative gain