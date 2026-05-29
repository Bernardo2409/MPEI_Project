function song_finder(nb_model, bloom_filter, sig_matrix, hash_params, titles, authors, languages, q, top_n)
% SONG_FINDER Interface limpa que usa Bloom, NB e MinHash

    if nargin < 9 || isempty(top_n), top_n = 3; end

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
            fprintf('\n 🎯 Música Encontrada:\n');
            fprintf('    Título:  %s\n', top_titles{1});
            fprintf('    Artista: %s\n', top_auth{1});
            fprintf('    (Confiança/Jaccard: %.4f)\n', top_scores(1));
            
            if numel(top_idx) > 1 && top_scores(2) > 0
                fprintf('\n Outras possibilidades:\n');
                for r = 2:numel(top_idx)
                    if top_scores(r) > 0
                        fprintf('  - %s (de %s)\n', top_titles{r}, top_auth{r});
                    end
                end
            end
        end
        fprintf('------------------------------------------------------\n');
    end
end
