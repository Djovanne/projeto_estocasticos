%% Setup - Projeto Identificação de Sistemas (Parte 2)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Nome: Giovanni A. S. de O.  %
% NUSP: 14575064              %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Objetivo: Identificação de Planta Oculta com Ruído Branco e Correlacionado

clear; clc; close all;

disp('Parte do Ruído Branco');
load('whites.mat'); % Carrega as matrizes X (Entrada) e Y (Saída)

% Extração de Parâmetros do ruido branco dos arquivos fornecidos
[num_realizacoes, K] = size(X); % ordem das variaveis estraidas, desgraca

%%%%%%%%%%%%%%%%%%%%%%%%%%%% Configuração do Filtro NLMS %%%%%%%%%%%%%%%%%%%%%

N = 35; % Ordem do filtro adaptativo
mu_branco = 0.1;       % Taxa de aprendizado
delta = 1e-6;          % Fator de regularização
filtro_branco = NLMSFilter(N, mu_branco, delta); % Instancia objeto (filtro) 

% Matriz de histórico de erro
hist_err_sq_branco = zeros(num_realizacoes, K);

%%%%%%%%%%%%%%%%%%%%%%%%%%%% Loop de Realizações (Ruído Branco) %%%%%%%%%%%%%%%%%%%%%
for r = 1 : num_realizacoes
    
    % Identa o sinal do arquivo de forma correta para ser usado
    u_real = X(r, :)';
    d_real = Y(r, :)';
    
    % seta todos os pesos com valor 0
    filtro_branco.reset(0, 0);
    
    % usa a funcao normal (ja que e só 100 realizacoes)
    for n = 1 : K
        y_est = filtro_branco.update(u_real(n), d_real(n));
        erro = d_real(n) - y_est;
        hist_err_sq_branco(r, n) = erro^2;
    end
    
    % para nao morrer de ansiedade
    if mod(r, 10) == 0
        fprintf('Processando realização branco %d de %d...\n', r, num_realizacoes);
    end
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%% Cálculos (MSE e EMSE) %%%%%%%%%%%%%%%%%%%%%%%%%%%%
MSE_branco = mean(hist_err_sq_branco, 1); % Erro Qurdrático Médio

% Erro quadrático medio em excessp
Jmin_branco = min(MSE_branco);
EMSE_branco = MSE_branco - Jmin_branco;

peso_final_branco = filtro_branco.weights; %pesos finais

%fprintf('EMSE (Branco): %e \n', EMSE_branco);
%fprintf('Coeficiente Descoberto (Branco): %f \n\n', peso_final_branco);

%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%% Loop de Realizações (Ruído correlacionado) %%%%%%%%%%%%%%%%%%%%%
disp('Parte do Ruído Correlacionado');
load('correl.mat'); % Sobrescreve X e Y

[num_realizacoes, K] = size(X); % ordem das variaveis estraidas

%%%%%%%%%%%%%%%%%%%%%%%%%%%% Configuração do Filtro NLMS %%%%%%%%%%%%%%%%%%%%%

%N = 35; % Ordem do filtro adaptativo
mu_correl = 0.1;       % Taxa de aprendizado
%delta = 1e-6;          % Fator de regularização
filtro_correl = NLMSFilter(N, mu_correl, delta); % Instancia objeto (filtro) 

% Matriz de histórico
hist_err_sq_correl = zeros(num_realizacoes, K);

%%%%%%%%%%%%%%%%%%%%%%%%%%%% Loop de Realizações (Ruído Branco) %%%%%%%%%%%%%%%%%%%%%
for r = 1 : num_realizacoes
    
    % Identa o sinal do arquivo de forma correta para ser usado
    u_real = X(r, :)';
    d_real = Y(r, :)';
    
    % seta todos os pesos com valor 0
    filtro_correl.reset(0, 0);
    
    % usa a funcao normal (ja que e só 100 realizacoes)
    for n = 1 : K
        y_est = filtro_correl.update(u_real(n), d_real(n));
        erro = d_real(n) - y_est;
        hist_err_sq_correl(r, n) = erro^2;
    end

     % para nao morrer de ansiedade
    if mod(r, 10) == 0
        fprintf('Processando realização correlacionado %d de %d...\n', r, num_realizacoes);
    end
end
%%%%%%%%%%%%%%%%%%%%%%%%%%%% Cálculos (MSE e EMSE) %%%%%%%%%%%%%%%%%%%%%%%%%%%%
MSE_correl = mean(hist_err_sq_correl, 1);

% Erro quadrático medio em excessp
Jmin_correl = min(MSE_correl);
EMSE_correl = MSE_correl - Jmin_correl;

peso_final_correl = filtro_correl.weights;

%fprintf('EMSE (Correlacionado): %e \n', EMSE_correl);
%fprintf('Coeficiente Descoberto (Correlacionado): %f \n', peso_final_correl);


%%%%%%%%%%%%%%%%%%% Gráficos %%%%%%%%%%%%%%%%%%%%%%%%%%%

Tamanho_janela = 15000;

figure('Name', 'Parte 2 - Planta Oculta', 'Position', [100, 100, 800, 600]);

% Comparação das Curvas de Aprendizado (MSE)
% Subgrafico superior
subplot(2,1,1);
% Curva inteira do sinal (o filtro converge antes)
plot(1:length(MSE_branco), 10*log10(MSE_branco), 'b', 'LineWidth', 1.5); hold on;
plot(1:length(MSE_correl), 10*log10(MSE_correl), 'r', 'LineWidth', 1.5);

% janela para focar no grafico e ver melhor um trecho especifico
xlim([0, Tamanho_janela]);

% nomes ao redor dos graficos
title('Curvas de Aprendizado (MSE) - Ruído Branco vs. Correlacionado');
xlabel('Iterações Temporais (n)');
ylabel('MSE (dB)');
legend('Ruído Branco', 'Ruído Correlacionado');
grid on;

% Gráfico 2: Os Pesos wo do correlacionado e branco
subplot(2,1,2);
plot(1:length(EMSE_branco), 10*log10(EMSE_branco), 'b', 'LineWidth', 1.5); hold on;
plot(1:length(EMSE_correl), 10*log10(EMSE_correl), 'r', 'LineWidth', 1.5);

xlim([0, Tamanho_janela]);

title('Curva de Aprendizado (EMSE) - Filtro NLMS');
xlabel('Iterações Temporais (n)');
ylabel('Metrica (dB)');
legend('EMSE(B)', 'EMSE(C)');
grid on;

% Gráfico 3: Os Pesos wo do correlacionado e branco
% Subgrafico inferior
figure('Name', 'Coeficientes Identificados', 'Position', [200, 200, 700, 500]);
%cria grafico de barras com os valores
bar([peso_final_branco, peso_final_correl]);
% nomes ao redor dos graficos
title('Coeficientes da Planta (w_0) Identificados');
set(gca, 'XTick', 1:5:N, 'XTickLabel', 1:5:N);
xlabel('Índice do Coeficiente');
ylabel('Amplitude do Ganho');
legend('Ruído Branco','Ruído Correlacionado');
grid on;

fprintf('tamanho tempo branco: %d\n', length(MSE_branco));
fprintf('tamanho tempo correlacionado: %d\n', length(MSE_correl));

%%%%%%%%%%%%%%%% tabela final %%%%%%%%%%%%%%%

% Nome dos coeficientes: w0, w1, w2, ...
nomes = strcat("w", string(0:length(peso_final_branco)-1))';

% Cria a tabela
T = table(nomes, ...
          peso_final_branco, ...
          peso_final_correl, ...
          'VariableNames', ...
          {'Coeficiente', 'Ruido_Branco', 'Ruido_Correlacionado'});

disp(T)

% Salva no Excel
writetable(T, 'Pesos_Finais.xlsx');
