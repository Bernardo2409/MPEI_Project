function test_minhash(sig_matrix, hash_params, titles, authors, lyrics, q, num_tests, top_n, q_original)
% TEST_MINHASH Automated script to validate MinHash accuracy.
%
% Chooses random songs, extracts an excerpt, and checks if MinHash
% finds the correct song in the Top N.

    script_dir = fileparts(fileparts(mfilename('fullpath')));
    addpath(fullfile(script_dir, 'minhash'));
    addpath(fullfile(script_dir, 'loads'));

    % Auto-load data if running standalone
    if nargin < 6
        fprintf('No data provided. Loading default dataset and building MinHash...\n');
        run(fullfile(script_dir, 'config.m'));
        q = MINHASH_SHINGLE_LEN;
        full_data_path = fullfile(script_dir, DATA_FILE);
        full_csv_path  = fullfile(script_dir, CSV_FILE);
        [lyrics, titles, authors, ~] = load_data(NUM_SONGS, full_data_path, full_csv_path);
        
        full_minhash_path = fullfile(script_dir, MINHASH_FILE);
        [sig_matrix, hash_params] = minhash_build(lyrics, MINHASH_K, q, full_minhash_path);
    end

    if nargin < 7, num_tests = 1000; end
    if nargin < 8, top_n = 10; end
    if nargin < 9, q_original = q; end
    
    fprintf('\n--- Automated Accuracy Test (%d tests) ---\n', num_tests);
    fprintf('Config: Shingles (q=%d), Hashes (k=%d), Top %d\n', q, size(sig_matrix, 1), top_n);
    fprintf('------------------------------------------------------------\n');

    if q ~= q_original
        fprintf('Warning: Chosen shingle length (q=%d) differs from current (q=%d).\n', q, q_original);
        fprintf('Building temporary matrix for testing...\n');
        
        current_k = size(sig_matrix, 1);
        if isfile('data/temp_q_test.mat'), delete('data/temp_q_test.mat'); end
        
        evalc('[sig_matrix, hash_params] = minhash_build(lyrics, current_k, q, "data/temp_q_test.mat");');
    end

    N = numel(titles);
    hits_top1 = 0;
    hits_partial = 0;
    total_jaccard = 0;

    for t = 1:num_tests
        idx_target = randi(N);
        target_title = titles{idx_target};
        target_lyric = lyrics{idx_target};
        
        clean_target = regexprep(target_lyric, '\[.*?\]', ' ');
        clean_target = regexprep(clean_target, '\(.*?\)', ' ');
        
        raw_words = split(strrep(clean_target, newline, ' '));
        raw_words = raw_words(~cellfun(@isempty, raw_words));
        
        if numel(raw_words) > 15
            num_words = randi([5, 8]);
            start_w = randi(numel(raw_words) - num_words);
            query_text_raw = strjoin(raw_words(start_w : start_w + num_words - 1), ' ');
        elseif ~isempty(raw_words)
            query_text_raw = strjoin(raw_words, ' ');
        else
            continue; 
        end

        [top_idx, top_scores, ~, ~] = minhash_find_similar(query_text_raw, sig_matrix, ...
                                      hash_params, titles, authors, q, top_n);

        is_hit = ~isempty(top_idx) && any(top_idx == idx_target);
        if is_hit && top_idx(1) == idx_target
            hits_top1 = hits_top1 + 1;
            status = 'SUCCESS (Top 1)';
        elseif is_hit
            hits_partial = hits_partial + 1;
            status = sprintf('PARTIAL (Found in Top %d)', top_n);
        else
            status = 'FAILED';
        end
        
        current_jaccard = 0;
        if ~isempty(top_scores), current_jaccard = top_scores(1); end
        total_jaccard = total_jaccard + current_jaccard;

        target_words = numel(pre_processamento(target_lyric));

        fprintf('Test %2d: %s\n', t, status);
        fprintf('  Target  : %s - %s [%d words]\n', target_title, authors{idx_target}, target_words);
        fprintf('  Excerpt : "%s"\n', query_text_raw);
        fprintf('  Top %d Results:\n', top_n);
        
        if isempty(top_idx) || top_scores(1) == 0
            fprintf('     (No matches found)\n');
        else
            for r = 1:numel(top_idx)
                if top_scores(r) == 0, break; end
                
                if top_idx(r) == idx_target
                    marker = '->';
                else
                    marker = '  ';
                end
                
                t_str = titles{top_idx(r)};
                if length(t_str) > 28, t_str = [t_str(1:27) '...']; end
                
                found_words = numel(pre_processamento(lyrics{top_idx(r)}));
                
                fprintf('     %s %2d. [%.4f] %-28s (by %-15s) | Words: %d\n', ...
                    marker, r, top_scores(r), t_str, authors{top_idx(r)}, found_words);
            end
        end
        fprintf('------------------------------------------------------------\n');
    end

    acc_top1 = (hits_top1 / num_tests) * 100;
    acc_topN = ((hits_top1 + hits_partial) / num_tests) * 100;
    avg_jaccard = total_jaccard / num_tests;
    
    fprintf('\n--- FINAL RESULTS ---\n');
    fprintf('Top 1 Accuracy : %5.1f%% (%d/%d tests)\n', acc_top1, hits_top1, num_tests);
    fprintf('Top %d Accuracy : %5.1f%% (%d/%d tests)\n', top_n, acc_topN, (hits_top1 + hits_partial), num_tests);
    fprintf('Avg Similarity : %.4f\n', avg_jaccard);
    fprintf('------------------------------------------------------------\n');
end
