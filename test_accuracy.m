function test_accuracy(sig_matrix, hash_params, titles, authors, lyrics, q, num_tests, top_n, q_original)
% TEST_ACCURACY  Script automatizado para validar a precisão do Song Finder.
%
% O script escolhe músicas aleatórias, extrai um verso e verifica se o
% MinHash consegue encontrar a música correta no Top N.

    if nargin < 7, num_tests = 10; end
    if nargin < 8, top_n = 10; end
    if nargin < 9, q_original = q; end
    
    fprintf('\n🚀 A iniciar Teste de Precisão Automatizado (%d testes)...\n', num_tests);
    fprintf('Configuração: Word-Shingles (q=%d), Hashes (k=%d), Mostrando Top %d\n', q, size(sig_matrix, 1), top_n);
    fprintf('------------------------------------------------------------\n');

    % Se o utilizador escolheu um q diferente do que está carregado na sig_matrix,
    % precisamos de reconstruir uma matriz temporária para este teste.
    if q ~= q_original
        fprintf('⚠️ Aviso: O tamanho de shingle escolhido (q=%d) difere do atual (q=%d).\n', q, q_original);
        fprintf('A construir matriz temporária para o teste...\n');
        
        current_k = size(sig_matrix, 1);
        if isfile('data/temp_q_test.mat'), delete('data/temp_q_test.mat'); end
        
        evalc('[sig_matrix, hash_params] = minhash_build(lyrics, current_k, q, "data/temp_q_test.mat");');
    end

    N = numel(titles);
    hits_top1 = 0;
    hits_partial = 0;
    total_jaccard = 0;

    for t = 1:num_tests
        % 1. Escolher uma música aleatória do dataset carregado
        idx_target = randi(N);
        target_title = titles{idx_target};
        target_lyric = lyrics{idx_target};
        
        % 2. Extrair um excerto (verso) da letra BRUTA (para mostrar ao utilizador)
        % Remover todas as meta-tags entre parêntesis retos e curvos antes de escolher o excerto
        clean_target = regexprep(target_lyric, '\[.*?\]', ' ');
        clean_target = regexprep(clean_target, '\(.*?\)', ' ');
        
        % Dividir a letra por espaços/quebras de linha
        raw_words = split(strrep(clean_target, newline, ' '));
        raw_words = raw_words(~cellfun(@isempty, raw_words));
        
        if numel(raw_words) > 15
            num_words = randi([5, 8]);
            start_w = randi(numel(raw_words) - num_words);
            query_text_raw = strjoin(raw_words(start_w : start_w + num_words - 1), ' ');
        elseif ~isempty(raw_words)
            query_text_raw = strjoin(raw_words, ' ');
        else
            continue; % Letra vazia ou inválida
        end

        % 3. Executar a busca MinHash passando o texto BRUTO
        % (O MinHash encarrega-se do pré-processamento)
        [top_idx, top_scores, ~, ~] = minhash_find_similar(query_text_raw, sig_matrix, ...
                                      hash_params, titles, authors, q, top_n);

        % 4. Validar resultado
        is_hit = ~isempty(top_idx) && any(top_idx == idx_target);
        if is_hit && top_idx(1) == idx_target
            hits_top1 = hits_top1 + 1;
            status = '✅ SUCESSO (Top 1)';
        elseif is_hit
            hits_partial = hits_partial + 1;
            status = sprintf('⚠️ PARCIAL (Encontrada no Top %d, mas não no topo)', top_n);
        else
            status = '❌ FALHOU';
        end
        
        current_jaccard = 0;
        if ~isempty(top_scores), current_jaccard = top_scores(1); end
        total_jaccard = total_jaccard + current_jaccard;

        % Contar palavras do alvo
        target_words = numel(pre_processamento(target_lyric));

        % Imprimir os detalhes do Teste
        fprintf('Teste %2d: %s\n', t, status);
        fprintf('  🎯 Alvo (Música Original) : %s - %s [%d palavras]\n', target_title, authors{idx_target}, target_words);
        fprintf('  ✂️ Excerto Extraído      : "%s"\n', query_text_raw);
        fprintf('  🔍 Top %d Encontrado pelo MinHash:\n', top_n);
        
        if isempty(top_idx) || top_scores(1) == 0
            fprintf('     (Nenhuma correspondência encontrada com Jaccard > 0)\n');
        else
            for r = 1:numel(top_idx)
                if top_scores(r) == 0, break; end
                
                % Assinalar a correta com uma seta
                if top_idx(r) == idx_target
                    marker = '->';
                else
                    marker = '  ';
                end
                
                t_str = titles{top_idx(r)};
                if length(t_str) > 28, t_str = [t_str(1:27) '…']; end
                
                % Contar palavras da música encontrada
                found_words = numel(pre_processamento(lyrics{top_idx(r)}));
                
                fprintf('     %s %2d. [%.4f] %-28s (por %-15s) | Tam: %d palav.\n', ...
                    marker, r, top_scores(r), t_str, authors{top_idx(r)}, found_words);
            end
        end
        fprintf('------------------------------------------------------------\n');

    end

    % 5. Relatório Final
    acc_top1 = (hits_top1 / num_tests) * 100;
    acc_topN = ((hits_top1 + hits_partial) / num_tests) * 100;
    avg_jaccard = total_jaccard / num_tests;
    
    fprintf('\n📊 RESULTADOS FINAIS:\n');
    fprintf('Taxa de Acerto (Top 1):  %5.1f%% (%d/%d testes)\n', acc_top1, hits_top1, num_tests);
    fprintf('Taxa de Acerto (Top %d): %5.1f%% (%d/%d testes) <-- (Sucesso + Parcial)\n', top_n, acc_topN, (hits_top1 + hits_partial), num_tests);
    fprintf('Similaridade Média: %.4f\n', avg_jaccard);
    fprintf('------------------------------------------------------------\n');
end
