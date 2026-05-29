function song_finder(nb_model, bloom_filter, sig_matrix, hash_params, titles, authors, languages, q, top_n)
% SONG_FINDER Interface limpa que usa Bloom, NB e MinHash

    if nargin < 9 || isempty(top_n), top_n = 5; end

    fprintf('\n╔══════════════════════════════════════════════════════╗\n');
    fprintf('║              🎵  MUSIC FINDER G6  🎵                 ║\n');
    fprintf('╚══════════════════════════════════════════════════════╝\n');

    while true
        query = input('\n► Insira um excerto da letra (ou "sair"): ', 's');
        if strcmpi(strtrim(query), 'sair'), break; end
        if isempty(strtrim(query)), continue; end

        fprintf('\nÀ procura de correspondências...\n');
        
        % 1. BLOOM FILTER (Pré-verificação)
        tokens_q = pre_processamento(query);
        known = 0;
        for i = 1:numel(tokens_q)
            [found, ~] = bloom_query(bloom_filter, tokens_q{i});
            if found, known = known + 1; end
        end
        if known == 0
            fprintf(' ⚠️ Bloom Filter: Palavras desconhecidas. A música pode não estar na base de dados.\n');
        end

        % 2. NAÏVE BAYES (Idioma)
        [pred_lang, ~, ~, ~] = nb_predict(nb_model, query);
        fprintf(' 🌍 Idioma Detetado (Naïve Bayes): %s\n', pred_lang);

        % 3. MINHASH (Procura exata)
        [top_idx, top_scores, top_titles, top_auth] = minhash_find_similar(query, sig_matrix, hash_params, titles, authors, q, top_n);
        
        if isempty(top_idx) || top_scores(1) == 0
            fprintf('\n ❌ Nenhuma música correspondente encontrada.\n');
        else
            % Contar quantos resultados reais temos (score > 0)
            valid_results = sum(top_scores > 0);
            
            fprintf('\n 📊 Top %d Músicas Mais Parecidas:\n', valid_results);
            fprintf('   %-3s | %-35s | %-20s | %s\n', 'Nº', 'Título', 'Artista', 'Jaccard');
            fprintf('   %s\n', repmat('-', 1, 75));
            
            for r = 1:valid_results
                t_str = top_titles{r};
                if length(t_str) > 33, t_str = [t_str(1:32) '…']; end
                
                a_str = top_auth{r};
                if length(a_str) > 18, a_str = [a_str(1:17) '…']; end
                
                fprintf('   %3d | %-35s | %-20s | %.4f\n', r, t_str, a_str, top_scores(r));
            end
            
            fprintf('\n 🎯 Melhor Correspondência:\n');
            fprintf('    🎵 %s — %s\n', top_titles{1}, top_auth{1});
        end
        fprintf('------------------------------------------------------\n');
    end
end
