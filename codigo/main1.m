%% Setup
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Nome: Giovanni A. S. de O.  %
% NUSP: 14575064              %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
%  O filtro escolhido para a atividade foi o FA NLMS
%  O objetivo dessa primeira parte é que o filtro convirja para o
%  do enunciado, que tem os pesos abaixo
%

% Limpa tudo
clear; clc; close all;

% pesos do filtro FIR do enuncuado da atividade
% A espressão desse filtro do enunciado é:
% Y = w0*u(n) + w1*u(n-1) ... +w9*u(n-9)
w_o = [
    -0.5247; % w0
    -0.2060; % w1
    0.3324;  % w2
    -0.2631; % w3
    0.2358;  % w4
    0.0304;  % w5
    0.3525;  % w6
    -0.4812; % w7
    -0.0485; % w8
    -0.2964  % w9
    ]; %desse jeito cria um vetor-coluna

%%%%%%%%%%%%%%%%%%%%%%%%%%%% Variaveis Gerais %%%%%%%%%%%%%%%%%%%%%
% Numero do comprimento temporal do sinal (ele tem 1000 indices)
K = 1000; 
% Quantidade de vezes que o filtro passará por um sinal diferente
num_realizacoes = 1000; 
% Ordem da planta/filtro (coloco 1 quero apenas o primeiro do 10x1, coluna)
N = size(w_o, 1);

%%%%%%%%%%%%%%%%%%%%%%%%%%% Variaveis do filtro NLMS %%%%%%%%%%%%%%%%%%%%%
mu = 0.1;       % Taxa de aprendisagem
delta = 1e-6;   % Fator de regulacao
filtro = NLMSFilter(N, mu, delta); %instancia objeto do filtro
% Matriz que guardará o MSE de cada janela que o filtro passar, por cada
% iteração (1000x1000)
hist_err_MSE = zeros(num_realizacoes, K);

%%%%%%%%%%%%%%%%%%%%%%%%%%%% Loop das realisasoes %%%%%%%%%%%%%%%%%%%%%%%
% Loop para cada execução do filtro conforme as realizações
disp('Iniciando filtro');

var_v = 0.001; % variancia do ruido branco

for r = 1 : num_realizacoes
    % gera a entrada bramca, como pedido no enunciado
    u = randn(K, 1); %dimensão do ruido (1000x1, linha)

    % guarda a saída do sinal após passar pelo filtro FIR do enunciado
    % y = filter(b, a, x))
    % a(1)*y(n) + a(2)*y(n-1)+... = b(1)*x(n)+b(2)*x(n-1)+...
    d = filter(w_o, 1, u);

    % Fazemos o ruído branco
    v = sqrt(var_v) * randn(K,1); 

    %saida total da planta
    %Y = wo*u + v (wo*u é a saida do filtro ideal acima, mais a variancia
    %aletória v)
    d = d + v;

    %peso inicial do filtro adaptativo a ser implementado. (para visualizar
    % a convergencia, que nem o pdf diz) 
    filtro.reset(0,0);

    %agora usamos o adaptativo e passamos ele por todo o sinal
    for n = 1 : K
        %Passamos a amostra atual
        y_estimado = filtro.update_mat(u(n), d(n));

        % Caucula o erro instantaneo e salca o quadrado dele
        error = d(n) - y_estimado;
        hist_err_MSE(r, n) = error^2;
    end

    % print na tela para saber se congelou
    if mod(r, 100) == 0
        fprintf('Processando realização %d de %d...\n', r, num_realizacoes);
    end

end
disp('Simulação feita');
%%%%%%%%%%%%%%%%%%%% Calculos dos erros %%%%%%%%%%%%%%%%%%%

% Erro quadrático medio
MSE = mean(hist_err_MSE, 1); % retorna uma linha com o valor medio de cada coluna (realizacao)

% Erro quadrático medio em excessp
Jmin = min(MSE);
EMSE = MSE - Jmin;

%%%%%%%%%%%%%%%%%%% Gráficos %%%%%%%%%%%%%%%%%%%%%%%%%%%

figure('Name', 'Parte 1 - Planta Conhecida');

% Plot do MSE 
subplot(2,1,1);
plot(1:K, 10*log10(MSE), 'b', 'LineWidth', 1.5); hold on;
plot(1:K, 10*log10(EMSE), 'Color', '#D95319', 'LineWidth', 1.5);
title('Curva de Aprendizado (MSE) - Filtro NLMS');
xlabel('Iterações Temporais (n)');
ylabel('Metrica (dB)');
legend('MSE(i)', 'EMSE(i)');
grid on;

% Plot de barras para comparar o vetor original com o vetor estimado 
subplot(2,1,2);
bar([w_o, filtro.weights]);
title('Comparação dos Pesos (Real vs. Estimado)');
xlabel('Índice do Peso');
ylabel('Amplitude');
legend('w^o (Planta Real)', 'w (Estimado pelo NLMS)', 'Location', 'best');
grid on;

%fprintf('EMSE: %d \n', EMSE);

writematrix(peso_final_correl,'pesos.csv');