clear;
close all;
pkg load signal;

N = 100000;
f0 = 1e6;
k = 100;
fs = k*f0;
dt = 1/fs;
t = 0:dt:((N/f0)-dt);

C = 1000*k;
f_noise = randn(1, length(t)) * C;
phi = 2*pi * cumsum(f_noise) * dt;


signal_clean = sin(2*pi*f0*t);
SNR_dB = 10;                 % отношение сигнал/шум в дБ
sigma_noise = rms(signal_clean) / (10^(SNR_dB/20));
noise_thermal = sigma_noise * randn(size(t));
signal_with_noise = signal_clean + noise_thermal;


% Пример генерации розового шума (1/f спектр) через формирующий фильтр
% Используем фильтр первого порядка с нулём в нуле
[b, a] = butter(1, 0.01, 'high');   % грубое приближение 1/f в ограниченной полосе
pink_noise = filter(b, a, randn(size(t)));

s_pulse = floor(mod((-t*f0)*2, 2));
s_pulse_noise = floor(mod((-t*f0 + 0.1*phi)*2, 2));


s_sine = sin(2.*pi.*f0.*t);
s_sine_noise = sin(2.*pi.*f0.*t + phi);


tmp = phi + 1*noise_thermal + 0.1*pink_noise;

figure(1);
[p, f_psd] = periodogram(tmp, [], [], fs);
loglog(f_psd, p); grid on;
title('Спектральная плотность фазового шума');

figure(2);
subplot(2, 1, 1);
plot(t, s_sine, t, s_sine_noise);
subplot(2, 1, 2);
plot(t, s_pulse, t, s_pulse_noise);

figure(3);
subplot(2, 1, 1);
hist(f_noise);
subplot(2, 1, 2);
hist(phi);

