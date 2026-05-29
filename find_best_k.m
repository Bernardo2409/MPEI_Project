function find_best_k(lyrics, titles, authors, q)
% FIND_BEST_K Avalia e gera um gráfico do desempenho do MinHash 
% para diferentes valores de K (Número de Hashes).

    if nargin < 4, q = 2; end

    % Gama de valores de K a testar (de 50 a 1000, em saltos de 50)
    k_values = 50:50:1000;
    num_tests = 40; % Número de excertos curtos a testar
    
    fprintf('\n============================================================\n');
    fprintf('  📊 ANÁLISE GRÁFICA DO PARÂMETRO K (Número de Hashes)\n');
    fprintf('============================================================\n');
    fprintf('A testar %d valores de K (de %d a %d).\n', length(k_values), k_values(1), k_values(end));
    fprintf('Serão usados %d excertos curtos por teste. Aguarde...\n\n', num_tests);

    N = numel(titles);
    rng(42, 'twister'); % Fixar semente para os testes serem justos
    
    % Preparar amostra de testes
    test_queries = cell(num_tests, 1);
    test_targets = zeros(num_tests, 1);
    
    valid_tests = 0;
    while valid_tests < num_tests
        idx = randi(N);
        tokens = pre_processamento(lyrics{idx});
        if numel(tokens) > 15
            % Extrair entre 5 a 8 palavras para simular um verso realista
            num_words = randi([5, 8]);
            start_w = randi(numel(tokens) - num_words);
            valid_tests = valid_tests + 1;
            test_queries{valid_tests} = strjoin(tokens(start_w : start_w + num_words - 1), ' ');
            test_targets(valid_tests) = idx;
        end
    end

    % Arrays para guardar os resultados do gráfico
    accuracy_results = zeros(length(k_values), 1);
    time_results     = zeros(length(k_values), 1);

    h_wait = waitbar(0, 'A analisar desempenho do MinHash...', 'Name', 'Avaliação de K');
    
    % Executar testes
    for ki = 1:length(k_values)
        current_k = k_values(ki);
        waitbar(ki / length(k_values), h_wait, sprintf('A avaliar K = %d...', current_k));
        
        % Apagar a matriz temporária para forçar a reconstrução com o novo K
        if isfile('data/temp_k_test.mat')
            delete('data/temp_k_test.mat');
        end
        
        tic;
        % minhash_build encarrega-se de criar o hp e a matriz corretamente
        evalc('[sig_mat, hp_generated] = minhash_build(lyrics, current_k, q, "data/temp_k_test.mat");');
        build_time = toc;
        
        hits = 0;
        for t = 1:num_tests
            % Fazer procura exata no MinHash usando os parâmetros GERADOS
            [top_idx, top_scores, ~, ~] = minhash_find_similar(test_queries{t}, sig_mat, hp_generated, titles, authors, q, 1);
            if ~isempty(top_idx) && top_scores(1) > 0 && top_idx(1) == test_targets(t)
                hits = hits + 1;
            end
        end
        
        accuracy_results(ki) = (hits / num_tests) * 100;
        time_results(ki)     = build_time;
    end
    
    close(h_wait);
    if isfile('data/temp_k_test.mat'), delete('data/temp_k_test.mat'); end

    % =====================================================================
    % GERAÇÃO DO GRÁFICO
    % =====================================================================
    figure('Name', 'Análise de Desempenho: Parâmetro K', 'Position', [100, 100, 900, 500]);
    
    % Subplot 1: Precisão vs K
    subplot(1, 2, 1);
    plot(k_values, accuracy_results, '-o', 'LineWidth', 2, 'MarkerSize', 6, 'Color', [0 0.4470 0.7410], 'MarkerFaceColor', [0 0.4470 0.7410]);
    grid on;
    title('Precisão vs. Número de Hashes (K)');
    xlabel('Valor de K (Número de Funções de Hash)');
    ylabel('Taxa de Acerto (%)');
    ylim([0 100]);
    
    % Encontrar o ponto onde a precisão estabiliza (o "joelho" da curva)
    [max_acc, idx_max] = max(accuracy_results);
    best_k_acc = k_values(idx_max);
    hold on;
    plot(best_k_acc, max_acc, 'r*', 'MarkerSize', 10, 'LineWidth', 2);
    text(best_k_acc, max_acc - 5, sprintf(' Máx: %.1f%% (K=%d)', max_acc, best_k_acc), 'Color', 'r', 'FontWeight', 'bold');
    
    % Subplot 2: Tempo vs K
    subplot(1, 2, 2);
    plot(k_values, time_results, '-s', 'LineWidth', 2, 'MarkerSize', 6, 'Color', [0.8500 0.3250 0.0980], 'MarkerFaceColor', [0.8500 0.3250 0.0980]);
    grid on;
    title('Custo Computacional vs. Número de Hashes (K)');
    xlabel('Valor de K (Número de Funções de Hash)');
    ylabel('Tempo de Construção da Matriz (Segundos)');
    
    fprintf('✅ Gráfico gerado com sucesso!\n');
    fprintf('Observe o gráfico: o K ideal é o ponto onde a curva da Precisão (esquerda)\n');
    fprintf('estabiliza (deixa de subir significativamente), antes que o tempo (direita)\n');
    fprintf('se torne um peso demasiado grande.\n\n');
end
