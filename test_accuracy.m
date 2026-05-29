function test_accuracy(sig_matrix, hash_params, titles, authors, lyrics, q, num_tests)
% TEST_ACCURACY  Script automatizado para validar a precisão do Song Finder.
%
% O script escolhe músicas aleatórias, extrai um verso e verifica se o
% MinHash consegue encontrar a música correta no Top 1.

    if nargin < 7, num_tests = 10; end
    
    fprintf('\n🚀 A iniciar Teste de Precisão Automatizado (%d testes)...\n', num_tests);
    fprintf('Configuração: Word-Shingles (q=%d), Hashes (k=%d)\n', q, size(sig_matrix, 1));
    fprintf('------------------------------------------------------------\n');

    N = numel(titles);
    hits = 0;
    total_jaccard = 0;

    for t = 1:num_tests
        % 1. Escolher uma música aleatória do dataset carregado
        idx_target = randi(N);
        target_title = titles{idx_target};
        target_lyric = lyrics{idx_target};
        
        % 2. Extrair um excerto (verso) da letra
        % USAR PRE_PROCESSAMENTO para garantir que o verso é igual ao que está no MinHash
        tokens = pre_processamento(target_lyric);
        
        if numel(tokens) > 15
            % Extrair entre 5 a 8 palavras para simular um verso realista
            num_words = randi([5, 8]);
            start_w = randi(numel(tokens) - num_words);
            query_text = strjoin(tokens(start_w : start_w + num_words - 1), ' ');
        elseif ~isempty(tokens)
            query_text = strjoin(tokens, ' ');
        else
            continue; % Letra vazia ou inválida
        end

        % 3. Executar a busca MinHash
        [top_idx, top_scores, ~, ~] = minhash_find_similar(query_text, sig_matrix, ...
                                      hash_params, titles, authors, q, 1);

        % 4. Validar resultado
        is_hit = ~isempty(top_idx) && (top_idx(1) == idx_target);
        if is_hit
            hits = hits + 1;
            status = '✅ SUCESSO';
        else
            status = '❌ FALHOU';
        end
        
        current_jaccard = 0;
        if ~isempty(top_scores), current_jaccard = top_scores(1); end
        total_jaccard = total_jaccard + current_jaccard;

        fprintf('Teste %2d: %s | Jaccard: %.4f | Excerto: "%s..."\n', ...
            t, status, current_jaccard, query_text(1:min(30, end)));
        if ~is_hit
            fprintf('          Esperado: %s | Obtido: %s\n', target_title, titles{top_idx(1)});
        end
    end

    % 5. Relatório Final
    accuracy = (hits / num_tests) * 100;
    avg_jaccard = total_jaccard / num_tests;
    
    fprintf('\n📊 RESULTADOS FINAIS:\n');
    fprintf('Taxa de Acerto: %.1f%% (%d/%d)\n', accuracy, hits, num_tests);
    fprintf('Similaridade Média: %.4f\n', avg_jaccard);
    fprintf('------------------------------------------------------------\n');
end
