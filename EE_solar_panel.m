S
%% EFFICIENCY ENHANCED SOLAR PANEL
% Conventional vs Smart Solar Panel Enhancement System
% Rated PV panel power: 200 W
% Simulation duration: 24 hours
%
% Enhancements:
% 1. Passive thermal management
% 2. Scheduled early-morning cleaning
% 3. Improved MPPT efficiency
% 4. Temperature and power monitoring

clear;
clc;
close all;

%% 1. PANEL AND SIMULATION PARAMETERS

P_rated = 200;           % Rated panel power (W)
dt = 5/60;               % Time step (hours)
t = 0:dt:24;             % Time (hours)

% Temperature coefficient of PV power
temp_coeff = 0.0045;     % 0.45% per degree C
T_STC = 25;              % Standard test temperature (deg C)

% Tracking efficiencies (illustrative assumptions)
eta_MPPT_conv = 0.85;
eta_MPPT_smart = 0.97;

% Dust transmission factors
dust_conv = 0.90;        % 10% soiling loss
dust_smart_dirty = 0.90;
dust_smart_clean = 0.99;

% Passive cooling improvement
cooling_reduction = 7;   % Temperature reduction in deg C

%% 2. SOLAR IRRADIANCE PROFILE

% Approximate clear-sky daily irradiance profile
G = zeros(size(t));      % W/m^2

sunrise = 6;
sunset = 18;

daytime = (t >= sunrise) & (t <= sunset);

G(daytime) = 900 .* sin( ...
    pi .* (t(daytime)-sunrise) ./ (sunset-sunrise));

% Scale peak irradiance to 1000 W/m^2
G = G .* (1000/900);

%% 3. AMBIENT TEMPERATURE PROFILE

% Illustrative hot-weather daily profile
T_ambient = 29 + 7 .* sin( ...
    2*pi*(t-9)/24);

%% 4. PV CELL TEMPERATURE MODEL

% Simplified empirical temperature model:
% Cell temperature rises with irradiance.
% The coefficients are illustrative, not measured values.

T_cell_conv = T_ambient + 0.030 .* G;
T_cell_smart = max(T_ambient, ...
    T_cell_conv - cooling_reduction .* (G > 0));

%% 5. DUST AND SCHEDULED CLEANING MODEL

% Conventional panel remains dusty throughout the day.
dust_factor_conv = dust_conv .* ones(size(t));

% Smart panel is cleaned at 05:00.
% Cleaning restores the assumed dust transmission factor.
% For a one-day comparison, the panel remains clean afterward.
dust_factor_smart = dust_smart_dirty .* ones(size(t));

cleaning_time = 5;   % Scheduled cleaning time in hours
dust_factor_smart(t >= cleaning_time) = dust_smart_clean;

%% 6. TEMPERATURE CORRECTION

% Standard linear PV temperature model.
% Power is not allowed to increase above its STC value
% solely because the cell temperature is below 25 deg C.

temp_factor_conv = max(0, ...
    1 - temp_coeff .* (T_cell_conv - T_STC));

temp_factor_smart = max(0, ...
    1 - temp_coeff .* (T_cell_smart - T_STC));

%% 7. POWER OUTPUT CALCULATION

% Conventional panel without effective MPPT
P_conv = P_rated .* (G/1000) ...
    .* temp_factor_conv ...
    .* dust_factor_conv ...
    .* eta_MPPT_conv;

% Enhanced panel with passive cooling, cleaning and MPPT
P_smart = P_rated .* (G/1000) ...
    .* temp_factor_smart ...
    .* dust_factor_smart ...
    .* eta_MPPT_smart;

% No solar power at night
P_conv(G == 0) = 0;
P_smart(G == 0) = 0;

%% 8. DAILY ENERGY AND PERFORMANCE IMPROVEMENT

E_conv = trapz(t, P_conv) / 1000;   % kWh
E_smart = trapz(t, P_smart) / 1000; % kWh

improvement = 100 * (E_smart-E_conv) / max(E_conv, eps);

peak_conv = max(P_conv);
peak_smart = max(P_smart);

fprintf('\n========================================\n');
fprintf(' EFFICIENCY ENHANCED SOLAR PANEL RESULTS\n');
fprintf('========================================\n');

fprintf('Rated PV panel power       : %.1f W\n', P_rated);
fprintf('Conventional peak power    : %.2f W\n', peak_conv);
fprintf('Enhanced peak power        : %.2f W\n', peak_smart);
fprintf('Conventional daily energy  : %.3f kWh\n', E_conv);
fprintf('Enhanced daily energy      : %.3f kWh\n', E_smart);
fprintf('Additional energy          : %.3f kWh\n', ...
    E_smart-E_conv);
fprintf('Daily energy improvement  : %.2f %%\n', improvement);

fprintf('========================================\n\n');

%% 9. PLOT 1: SOLAR IRRADIANCE

figure('Name','Solar Irradiance','Color','w');

plot(t, G, 'LineWidth', 2);
grid on;
xlabel('Time (hours)');
ylabel('Solar Irradiance (W/m^2)');
title('24-Hour Solar Irradiance Profile');
xlim([0 24]);

%% 10. PLOT 2: PANEL TEMPERATURE

figure('Name','Panel Temperature','Color','w');

plot(t, T_cell_conv, 'LineWidth', 2);
hold on;
plot(t, T_cell_smart, 'LineWidth', 2);
yline(25, '--', 'STC Temperature');
grid on;

xlabel('Time (hours)');
ylabel('PV Cell Temperature (deg C)');
title('Conventional vs Enhanced Panel Temperature');
legend('Conventional Panel','Enhanced Panel', ...
    'Location','best');
xlim([0 24]);

%% 11. PLOT 3: POWER OUTPUT COMPARISON

figure('Name','Power Comparison','Color','w');

plot(t, P_conv, 'LineWidth', 2);
hold on;
plot(t, P_smart, 'LineWidth', 2);
yline(P_rated, '--', 'Rated Power');
grid on;

xlabel('Time (hours)');
ylabel('Output Power (W)');
title('Conventional vs Smart Solar Panel Output');
legend('Conventional Panel','Enhanced Panel', ...
    'Rated Power','Location','best');
xlim([0 24]);

%% 12. PLOT 4: DAILY ENERGY COMPARISON

figure('Name','Energy Comparison','Color','w');

bar([E_conv E_smart]);
set(gca, 'XTickLabel', ...
    {'Conventional Panel','Enhanced Panel'});

ylabel('Daily Energy (kWh)');
title('Daily Energy Generation Comparison');
grid on;

%% 13. PLOT 5: POWER GAIN

figure('Name','Power Gain','Color','w');

power_gain = P_smart - P_conv;

plot(t, power_gain, 'LineWidth', 2);
yline(0, '--');
grid on;

xlabel('Time (hours)');
ylabel('Additional Power (W)');
title('Power Gain from Enhancement System');
xlim([0 24]);

%% 14. MONITORING DASHBOARD

figure('Name','Smart Solar Monitoring','Color','w');

subplot(2,2,1);
plot(t, G, 'LineWidth', 1.5);
grid on;
xlabel('Time (h)');
ylabel('W/m^2');
title('Solar Irradiance');

subplot(2,2,2);
plot(t, T_cell_smart, 'LineWidth', 1.5);
grid on;
xlabel('Time (h)');
ylabel('Temperature (deg C)');
title('Enhanced Panel Temperature');

subplot(2,2,3);
plot(t, P_smart, 'LineWidth', 1.5);
grid on;
xlabel('Time (h)');
ylabel('Power (W)');
title('Enhanced Panel Power');

subplot(2,2,4);
bar([E_conv E_smart]);
set(gca,'XTickLabel',{'Conventional','Enhanced'});
ylabel('Energy (kWh)');
title(sprintf('Daily Gain = %.1f%%', improvement));
grid on;

sgtitle('Efficiency Enhanced Solar Panel Monitoring');
