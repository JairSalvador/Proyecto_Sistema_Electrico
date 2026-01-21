% --- PROYECTO: ETAPA 2 - MODELADO CON MATLAB (DATOS REALES) ---

%% 1. DEFINICIÓN DE PARÁMETROS DEL SISTEMA
% Valores extraídos de la tabla "Sistema eléctrico"
R  = 30;      
L1 = 10e-3;   
L2 = 3.3e-3;   
C1 = 100e-6;   
C2 = 10e-6;    

%% 2. MODELO NUMÉRICO Y FUNCIÓN DE TRANSFERENCIA
% Ecuación diferencial normalizada (Etapa 1)
% Coeficientes del Denominador
a4 = 1;
a3 = R / L2;
a2 = (1/(C2*L2)) + (1/(C1*L2)) + (1/(C1*L1));
a1 = R / (C1*L1*L2);
a0 = 1 / (C1*L1*L2);
den = [a4 a3 a2 a1 a0];

% Coeficientes del Numerador (dv(t)/dt implica multiplicar por 's')
b1 = 1 / (C1*L1*L2);
num = [b1 0]; 

% Creación del sistema
sys = tf(num, den);

disp('--- Función de Transferencia H(s) ---');
sys

%% 3. ESTABILIDAD
disp('--- Análisis de Estabilidad ---');

% Mapa de Polos y Ceros
figure('Name', 'Estabilidad: Polos y Ceros');
pzmap(sys);
grid on;
title('Mapa de Polos y Ceros');

% Verificar estabilidad numérica
polos = pole(sys);
disp('Polos del sistema:');
disp(polos);

if all(real(polos) < 0)
    disp('>> CONCLUSIÓN: Sistema ESTABLE.');
else
    disp('>> CONCLUSIÓN: Sistema INESTABLE.');
end

%% 4. PARÁMETROS DE DISEÑO
disp('--- Frecuencia Natural y Amortiguamiento ---');
damp(sys);

%%RESPUESTAS EN EL TIEMPO

% AJUSTE DE TIEMPO:
% Frecuencia de entrada = 60 Hz -> Periodo T = 1/60 ≈ 0.016 s.
% Para ver ~6 ciclos claramente, simulamos hasta 0.1 segundos.
t = 0:0.0001:0.1; 

figure('Name', 'Respuestas en el Tiempo');

% A) Respuesta al Impulso
subplot(2,2,1);
impulse(sys, t);
title('Respuesta al Impulso');
grid on;

% B) Respuesta al Escalón
subplot(2,2,2);
step(sys, t);
title('Respuesta al Escalón');
grid on;

% C) Respuesta Forzada (Entrada Senoidal AC)
% Datos: 12 Volts, 60 Hz
f_hz = 60;
w_rad = 2 * pi * f_hz; % Frecuencia angular aprox 377 rad/s
A_in = 12;             % Amplitud

u_sen = A_in * sin(w_rad * t); 
[y_forzada, ~] = lsim(sys, u_sen, t);

subplot(2,2,3);
plot(t, u_sen, 'r--', t, y_forzada, 'b', 'LineWidth', 1.5);
legend('Entrada (12V 60Hz)', 'Salida (Corriente)');
title('Respuesta Forzada Senoidal');
xlabel('Tiempo (s)'); ylabel('Amplitud');
grid on;

% D) Respuesta Libre (Condiciones Iniciales)
% Datos: x(0)=2, x'(0)=1, x''(0)=0
% Convertimos a Espacio de Estados para poder usar condiciones iniciales
[A,B,C,D] = tf2ss(num, den);
sys_ss = ss(A,B,C,D);

% Vector de condiciones iniciales (asumiendo mapeo directo a estados)
% Dado que es orden 4, rellenamos el cuarto estado con 0.
x0 = [2; 1; 0; 0]; 

subplot(2,2,4);
initial(sys_ss, x0, t);
title('Respuesta Libre (Condiciones Iniciales)');
grid on;

%% 6. RESPUESTA EN FRECUENCIA

figure('Name', 'Respuesta en Frecuencia');
% Diagrama de Bode
subplot(2,1,1);
bode(sys);
grid on;
title('Diagrama de Bode');

% Diagrama de Nyquist
subplot(2,1,2);
nyquist(sys);
grid on;
title('Diagrama de Nyquist');