
%% EFFICIENCY ENHANCED SOLAR PANEL - SIMULINK MODEL
% Conventional vs Enhanced Solar Panel
% Features:
% 1. Passive cooling
% 2. Scheduled cleaning
% 3. MPPT efficiency improvement
% 4. 24-hour solar power comparison
%
% Requirement: MATLAB + Simulink

clear; clc; close all;

%% PARAMETERS
mdl = 'Efficiency_Enhanced_Solar_Panel';
Prated = 200;
dt = 5/60;                     % hours
t = (0:dt:24)';
ts = t * 3600;                 % seconds

tempCoeff = 0.0045;
Tref = 25;
etaConv = 0.85;
etaSmart = 0.97;
cooling = 7;

%% SOLAR IRRADIANCE
G = zeros(size(t));
day = t >= 6 & t <= 18;
G(day) = 1000*sin(pi*(t(day)-6)/12);
G = max(G,0);

%% AMBIENT AND CELL TEMPERATURE
Tamb = 29 + 7*sin(2*pi*(t-9)/24);

Tconv = Tamb + 0.030*G;
Tsmart = max(Tamb,Tconv-cooling.*(G>0));

%% DUST CLEANING MODEL
dustConv = 0.90*ones(size(t));
dustSmart = 0.90*ones(size(t));
dustSmart(t >= 5) = 0.99;      % Cleaning at 5 AM

%% TEMPERATURE FACTOR
fConv = max(0,1-tempCoeff*(Tconv-Tref));
fSmart = max(0,1-tempCoeff*(Tsmart-Tref));

%% PANEL OUTPUT POWER
Pconv = Prated*(G/1000).*fConv.*dustConv*etaConv;
Psmart = Prated*(G/1000).*fSmart.*dustSmart*etaSmart;

Pconv(G==0) = 0;
Psmart(G==0) = 0;

%% ENERGY CALCULATION
Econv = trapz(t,Pconv)/1000;
Esmart = trapz(t,Psmart)/1000;
gain = 100*(Esmart-Econv)/max(Econv,eps);

fprintf('\n===== SOLAR PANEL RESULTS =====\n');
fprintf('Conventional Energy = %.3f kWh\n',Econv);
fprintf('Enhanced Energy     = %.3f kWh\n',Esmart);
fprintf('Energy Improvement  = %.2f %%\n',gain);

%% CREATE TIMESERIES FOR SIMULINK
solarData = timeseries(G,ts);
ambientData = timeseries(Tamb,ts);
convTempData = timeseries(Tconv,ts);
smartTempData = timeseries(Tsmart,ts);
convPowerData = timeseries(Pconv,ts);
smartPowerData = timeseries(Psmart,ts);

assignin('base','solarData',solarData);
assignin('base','ambientData',ambientData);
assignin('base','convTempData',convTempData);
assignin('base','smartTempData',smartTempData);
assignin('base','convPowerData',convPowerData);
assignin('base','smartPowerData',smartPowerData);

%% CREATE SIMULINK MODEL
if bdIsLoaded(mdl)
    close_system(mdl,0);
end

if exist([mdl '.slx'],'file')
    delete([mdl '.slx']);
end

new_system(mdl);
open_system(mdl);

set_param(mdl,...
    'StopTime',num2str(ts(end)),...
    'Solver','FixedStepDiscrete',...
    'FixedStep',num2str(dt*3600));

%% ADD INPUT SIGNAL BLOCKS
add_block('simulink/Sources/From Workspace',...
    [mdl '/Solar Irradiance'],...
    'VariableName','solarData',...
    'Position',[40 40 180 70]);

add_block('simulink/Sources/From Workspace',...
    [mdl '/Ambient Temperature'],...
    'VariableName','ambientData',...
    'Position',[40 130 180 160]);

add_block('simulink/Sources/From Workspace',...
    [mdl '/Conventional Temperature'],...
    'VariableName','convTempData',...
    'Position',[40 220 180 250]);

add_block('simulink/Sources/From Workspace',...
    [mdl '/Enhanced Temperature'],...
    'VariableName','smartTempData',...
    'Position',[40 310 180 340]);

add_block('simulink/Sources/From Workspace',...
    [mdl '/Conventional Power'],...
    'VariableName','convPowerData',...
    'Position',[40 420 180 450]);

add_block('simulink/Sources/From Workspace',...
    [mdl '/Enhanced Power'],...
    'VariableName','smartPowerData',...
    'Position',[40 510 180 540]);

%% ADD SCOPES
add_block('simulink/Sinks/Scope',...
    [mdl '/Irradiance Scope'],...
    'Position',[300 40 340 80]);

add_block('simulink/Signal Routing/Mux',...
    [mdl '/Temperature Mux'],...
    'Inputs','3',...
    'Position',[260 140 265 270]);

add_block('simulink/Sinks/Scope',...
    [mdl '/Temperature Scope'],...
    'Position',[350 180 390 220]);

add_block('simulink/Signal Routing/Mux',...
    [mdl '/Power Mux'],...
    'Inputs','2',...
    'Position',[260 420 265 520]);

add_block('simulink/Sinks/Scope',...
    [mdl '/Power Scope'],...
    'Position',[350 450 390 490]);

%% CONNECT IRRADIANCE
add_line(mdl,'Solar Irradiance/1',...
    'Irradiance Scope/1','autorouting','on');

%% CONNECT TEMPERATURE SIGNALS
add_line(mdl,'Ambient Temperature/1',...
    'Temperature Mux/1','autorouting','on');

add_line(mdl,'Conventional Temperature/1',...
    'Temperature Mux/2','autorouting','on');

add_line(mdl,'Enhanced Temperature/1',...
    'Temperature Mux/3','autorouting','on');

add_line(mdl,'Temperature Mux/1',...
    'Temperature Scope/1','autorouting','on');

%% CONNECT POWER SIGNALS
add_line(mdl,'Conventional Power/1',...
    'Power Mux/1','autorouting','on');

add_line(mdl,'Enhanced Power/1',...
    'Power Mux/2','autorouting','on');

add_line(mdl,'Power Mux/1',...
    'Power Scope/1','autorouting','on');

%% SAVE AND RUN
save_system(mdl);

sim(mdl);

fprintf('\nSimulink model created successfully.\n');
fprintf('Model name: %s.slx\n',mdl);

%% PLOT RESULTS
figure('Name','Solar Panel Comparison','Color','w');

subplot(3,1,1);
plot(t,G,'LineWidth',1.5);
grid on;
ylabel('Irradiance (W/m^2)');
title('Solar Irradiance');

subplot(3,1,2);
plot(t,Tconv,'LineWidth',1.5);
hold on;
plot(t,Tsmart,'LineWidth',1.5);
grid on;
ylabel('Temperature (deg C)');
legend('Conventional','Enhanced');
title('Panel Temperature');

subplot(3,1,3);
plot(t,Pconv,'LineWidth',1.5);
hold on;
plot(t,Psmart,'LineWidth',1.5);
grid on;
xlabel('Time (hours)');
ylabel('Power (W)');
legend('Conventional','Enhanced');
title('Solar Panel Power Output');
