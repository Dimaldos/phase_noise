clear;
close all;
pkg load signal;
pkg load ltfat;

N = 10000;
f0 = 1e6;
k = 1000;
fs = k*f0;
dt = 1/fs;
t = 0:dt:((N/f0)-dt);

s_sine = sin(2.*pi.*f0.*t);
s_pulse = floor(mod((-t*f0)*2, 2));


SNR_dB = 10;
sigma_noise = rms(s_sine) / (10^(SNR_dB/20));
noise_thermal = sigma_noise * randn(size(t));

C = f0/1000;
f_noise = randn(1, length(t)) * C;
phase_noise = 2*pi * cumsum(f_noise) * dt;

pink_noise = pinknoise(length(t))';

s_sine_phase_noise = sin(2.*pi.*f0.*t + phase_noise);
s_pulse_phase_noise = floor(mod((-t*f0 + 0.1*phase_noise)*2, 2));

noise_sum = phase_noise + 1*noise_thermal + 0.1*pink_noise;

figure(1);
[p, f_psd] = periodogram(noise_sum, [], [], fs);
loglog(f_psd, p); grid on;
title('Спектральная плотность суммарного шума');


seed = randn(1, length(t));

brown_noise = cumsum(seed*f0/1000);

phase_noise = cumsum(seed.*k) * dt;
phase_noise2 = cumsum(seed) * dt;

figure(2);
subplot(2,1,1);
[p, f_psd] = periodogram(brown_noise, [], [], fs);
loglog(f_psd, p); grid on;
title('Спектральная плотность коричневого шума');

subplot(2,1,2);
[p, f_psd] = periodogram(phase_noise, [], [], fs);
[p2, f_psd2] = periodogram(phase_noise2, [], [], fs);
loglog(f_psd, p, f_psd2, p2); grid on;
title('Спектральная плотность коричневого шума 2');

