% faz a definicao da classe do filtro NLMS

classdef NLMSFilter < handle

    % Delaração das variáveis privadas
    properties (SetAccess = private, GetAccess = public)

        weights     % Matriz de pesos do filtro (w)
        delay_line  % Buffer de entrada (u) - Comtem dados do presente e passado apenas

        mu          % Taxa de Aprendizado (igual neurônio artificial)
        delta       % Fator de Regularizção (para não dividir por zero na normalização)

        N           % Ordem do filtro (numero de amostras que ele olha no passado)
    end
    % Agora das publicas (methods especifico para funcoes, properties para
    % variaveis
    methods (Access = public)
        
        %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
        % Construtor da classe (nnao retorna nada)
        function obj = NLMSFilter(order, learning_rate, regularization)
            obj.N = order;                      % salva a ordem no construtor
            obj.mu = learning_rate;             % Salva a taxa de aprendizagem
            obj.delta = regularization;         % Salva o fator de regularização
            obj.weights = zeros(order, 1);      % Inicializa a matriz de pesos
            obj.delay_line = zeros(order, 1);   % Inicializa o buffer de entrada com zero
        end

        %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
        % Atualização dos pesos do filtro, retorna y
        % input_sample = entrada atual
        % desired_sample = saida alvo (ideal)
        function y = update(obj, input_sample, desired_sample)

            % Atualiza o vetor de entrada, inserindo o novo dado na pilha
            obj.delay_line = ...
            [...
                input_sample;             % Amostra de entrada
                obj.delay_line(1:obj.N-1) % Começa a partir da posicao 1, até a N-1 (penultima)
            ];

            y = 0;       % saida que será estimada
            norm_sq = 0; % normalizacao da entrada
            
            % Faz duas coisas nesse laço;
            % 1-Calcula o valor da saida com base nos pesos: 
            % Y(n) = Wo*u(n) + ... + WN*u(n-N)
            % 2-A Energia do valor de entrada
            % E = u(n)*u(n)       

            for i = 1 : obj.N % avança ate a ordem do filtro
                %idx  = obj.N - i; % indice atual do vetor 
                u_mom = obj.delay_line(i); % entrada do momento u(i)

                y = y + obj.weights(i)*u_mom; % Saida vetor de entrada
                norm_sq = norm_sq + u_mom^2;  % Energia do momento
            end

            % Agora calcula o erro da predição do dado
            error = desired_sample - y;

            % Agora vem o algoritmo NLMS que consiste no passo de
            % adaptacao do filtro, igual a um neuronio

            update_factor = (obj.mu*error)/(norm_sq + obj.delta);

            % ultima parte, por fim atualiza os pesos do filtro
            for i = 1 : obj.N
                u_mom = obj.delay_line(i); % entrada do momento u(i)
                obj.weights(i) = obj.weights(i) + update_factor * u_mom; % atualizacao em si
            end 
        end

%%%%%%%%% funcao para o matlab (estava sem paciencia com a anterior, pois matlab demora) %%%$$$
 
        function y = update_mat(obj, input_sample, desired_sample)
            obj.delay_line = [input_sample; obj.delay_line(1:obj.N-1)];
            
            y = obj.weights' * obj.delay_line;
            norm_sq = obj.delay_line' * obj.delay_line;
            
            error = desired_sample - y;
            update_factor = (obj.mu * error) / (norm_sq + obj.delta);
            
            obj.weights = obj.weights + update_factor * obj.delay_line; 
        end
        %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

        % tem como objetivo setar os valores iniciais de entrada e saida
        % (para nao ir para o alem)
        function reset(obj, default_weight, default_buffer)
            % seta o valor para os dois vetores 
            for i = 1 : obj.N
                obj.weights(i) = default_weight;
                obj.delay_line(i) = default_buffer;
            end
        end
    end
end