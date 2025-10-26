%% ========================================================================
%  DC Motor PID Controller Design and Analysis
%  Author: Suraj Karki
%  Objective:
%   1. Model the DC Motor system
%   2. Simulate and analyse the open-loop response
%   3. Design and test optimised P, PI, and PID controllers
% ========================================================================

% Motor parameters
R = 1;      %[Ohm]
L = 0.5;    %[H]
Kt = 0.01;  %[N*m/Amp]
J = 0.01;   %[Kg*m^2]
Ke = 0.01;  %[V/(rad/s)]
b = 0.1;    %[N.m.s/rad]

%% 2. Transfer Function Model of DC Motor
s = tf('s');
G = Kt / ((L*s + R)*(J*s + b) + Kt*Ke);
disp('DC Motor Transfer Function:')
G

%% 3. Open-Loop Step Response
figure('Name','Open-Loop Response');
step(G);
title('Open-Loop Step Response of DC Motor');
ylabel('Angular Speed (rad/s)');
grid on;

info = stepinfo(G);
fprintf('\nOpen-Loop Step Response Characteristics:\n');
disp(info);

%% ========================================================================
%   CLOSED-LOOP CONTROLLER DESIGN
% ========================================================================

% Auto-tune using MATLAB pidtune
[Cp,  infoP]  = pidtune(G, 'P');
[Cpi, infoPI] = pidtune(G, 'PI');
[Cpid,infoPID]= pidtune(G, 'PID');


% Extract tuned gains
Kp_P  = Cp.Kp;
Kp_PI = Cpi.Kp; Ki_PI = Cpi.Ki;
Kp_PID = Cpid.Kp; Ki_PID = Cpid.Ki; Kd_PID = Cpid.Kd;
disp(class(Cpid));

% Display the tuned controller gains in a formatted table
gainsTable = table( ...
    [Kp_P; Kp_PI; Kp_PID], ...
    [0; Ki_PI; Ki_PID], ...
    [0; 0; Kd_PID], ...
    'VariableNames', {'Kp', 'Ki', 'Kd'}, ...
    'RowNames', {'P Controller', 'PI Controller', 'PID Controller'} );
fprintf('\n=== Tuned Controller Gains ===\n');
disp(gainsTable);

fprintf('\n=== Tuned Controller Gains ===\n');
fprintf('P:   Kp = %.4f\n', Kp_P);
fprintf('PI:  Kp = %.4f, Ki = %.4f\n', Kp_PI, Ki_PI);
fprintf('PID: Kp = %.4f, Ki = %.4f, Kd = %.4f\n', Kp_PID, Ki_PID, Kd_PID);

%% 6. P Controller
T_P = feedback(Cp*G, 1);

figure('Name','P Controller Response');
step(T_P);
title('Closed-Loop Step Response with Tuned P Control');
ylabel('Angular Speed (rad/s)');
grid on;
fprintf('\nP Controller Step Response Info:\n');
disp(stepinfo(T_P));

%% 7. PI Controller
T_PI = feedback(Cpi*G, 1);

figure('Name','PI Controller Response');
step(T_PI);
title('Closed-Loop Step Response with Tuned PI Control');
ylabel('Angular Speed (rad/s)');
grid on;
fprintf('\nPI Controller Step Response Info:\n');
disp(stepinfo(T_PI));

%% 8. PID Controller
T_PID = feedback(Cpid*G, 1);

figure('Name','PID Controller Response');
step(T_PID);
title('Closed-Loop Step Response with Tuned PID Control');
ylabel('Angular Speed (rad/s)');
grid on;
fprintf('\nPID Controller Step Response Info:\n');
disp(stepinfo(T_PID));

%% ========================================================================
%   PERFORMANCE COMPARISON
% ========================================================================

t = 0:0.001:3; % time vector for comparison
[yP, ~]   = step(T_P, t);
[yPI, ~]  = step(T_PI, t);
[yPID, ~] = step(T_PID, t);

figure('Name','Comparison of Controller Responses');
plot(t, yP, 'r', 'LineWidth',1.2); hold on;
plot(t, yPI, 'b', 'LineWidth',1.2);
plot(t, yPID, 'g', 'LineWidth',1.2);
legend('P Controller', 'PI Controller', 'PID Controller', 'Location','best');
title('Closed-Loop Responses of Tuned P, PI, and PID Controllers');
xlabel('Time (s)');
ylabel('Angular Speed (rad/s)');
grid on;

%% ========================================================================
%   ANALYSIS TABLE
% ========================================================================

info = stepinfo(G);
infoP   = stepinfo(T_P);
infoPI  = stepinfo(T_PI);
infoPID = stepinfo(T_PID);

Results = table( ...
    [info.RiseTime; infoP.RiseTime; infoPI.RiseTime; infoPID.RiseTime], ...
    [info.Overshoot; infoP.Overshoot; infoPI.Overshoot; infoPID.Overshoot], ...
    [info.SettlingTime; infoP.SettlingTime; infoPI.SettlingTime; infoPID.SettlingTime], ...
    [info.Undershoot; infoP.Undershoot; infoPI.Undershoot; infoPID.Undershoot],...
    'VariableNames', {'RiseTime_s', 'Overshoot_%', 'SettlingTime_s', 'Undershoot'}, ...
    'RowNames', {'Open Loop', 'P Controller', 'PI Controller', 'PID Controller'} );

disp('=== Controller Performance Comparison ===');
disp(Results);

%% ========================================================================
%   SUMMARY PLOT
% ========================================================================

figure('Name','Open-loop vs Tuned Controllers');
step(G, T_P, T_PI, T_PID, 5)
legend('Open-loop', 'Tuned P', 'Tuned PI', 'Tuned PID', 'Location','best');
title('Open-loop vs Tuned P, PI, and PID Controllers');
ylabel('Angular Speed (rad/s)');
grid on;
