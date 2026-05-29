function song_finder(nb_model, bloom_filter, sig_matrix, hash_params, titles, authors, languages, q, top_n)

    if nargin < 9 || isempty(top_n), top_n = 5; end

    while true
        query = input('\n> Enter a lyrics excerpt (or "exit"): ', 's');
        if strcmpi(strtrim(query), 'exit'), break; end
        if isempty(strtrim(query)), continue; end

        fprintf('\nSearching for matches...\n');
        
        % 1. BLOOM FILTER (Pre-check)
        tokens_q = pre_processamento(query);
        known = 0;
        for i = 1:numel(tokens_q)
            [found, ~] = bloom_query(bloom_filter, tokens_q{i});
            if found, known = known + 1; end
        end
        if known == 0
            fprintf(' [Warning] Bloom Filter: Unknown words. The song might not be in the database.\n');
        end

        % 2. NAIVE BAYES (Language)
        [pred_lang, ~, ~, ~] = nb_predict(nb_model, query);
        fprintf(' [Language Detected] Naive Bayes: %s\n', pred_lang);

        % 3. MINHASH (Exact search)
        [top_idx, top_scores, top_titles, top_auth] = minhash_find_similar(query, sig_matrix, hash_params, titles, authors, q, top_n);
        
        if isempty(top_idx) || top_scores(1) == 0
            fprintf('\n [No Match] No corresponding song found.\n');
        else
            valid_results = sum(top_scores > 0);
            
            fprintf('\n [Top %d Most Similar Songs]\n', valid_results);
            fprintf('   %-3s | %-35s | %-20s | %s\n', 'No.', 'Title', 'Artist', 'Jaccard');
            fprintf('   %s\n', repmat('-', 1, 75));
            
            for r = 1:valid_results
                t_str = top_titles{r};
                if length(t_str) > 33, t_str = [t_str(1:32) '...']; end
                
                a_str = top_auth{r};
                if length(a_str) > 18, a_str = [a_str(1:17) '...']; end
                
                fprintf('   %3d | %-35s | %-20s | %.4f\n', r, t_str, a_str, top_scores(r));
            end
            
            fprintf('\n [Best Match]\n');
            fprintf('    %s — %s\n', top_titles{1}, top_auth{1});
        end
    end
end
