function find_best_k(lyrics, titles, authors, q)

% for different values of K (Number of Hashes).
    if nargin < 4 
        script_dir = fileparts(fileparts(mfilename('fullpath'))); % Get root dir
        run(fullfile(script_dir, 'config.m')); 
        q = MINHASH_SHINGLE_LEN; 
    end
    
    if nargin < 3
        fprintf('No data provided. Loading default dataset...\n');
        full_data_path = fullfile(script_dir, DATA_FILE);
        full_csv_path  = fullfile(script_dir, CSV_FILE);
        addpath(fullfile(script_dir, 'loads'));
        [lyrics, titles, authors, ~] = load_data(NUM_SONGS, full_data_path, full_csv_path);
    end

    % Range of K values to test (from 50 to 1000, in steps of 50)
    k_values = 50:50:1000;
    num_tests = 40; % Number of short excerpts to test
    
    fprintf(' k Parameteres\n');
    fprintf('Testing %d values of K (from %d to %d).\n', length(k_values), k_values(1), k_values(end));
    fprintf('%d short excerpts will be used per test. Please wait...\n\n', num_tests);

    N = numel(titles);
    % Use base rnd variable from config or default if missing
    try
        rng_seed = rnd;
    catch
        rng_seed = 42;
    end
    rng(rng_seed, 'twister'); % Fix seed so tests are fair
    
    % Prepare test sample
    test_queries = cell(num_tests, 1);
    test_targets = zeros(num_tests, 1);
    
    valid_tests = 0;
    while valid_tests < num_tests
        idx = randi(N);
        tokens = pre_processamento(lyrics{idx});
        if numel(tokens) > 15
            % Extract between 5 and 8 words to simulate a realistic verse
            num_words = randi([5, 8]);
            start_w = randi(numel(tokens) - num_words);
            valid_tests = valid_tests + 1;
            test_queries{valid_tests} = strjoin(tokens(start_w : start_w + num_words - 1), ' ');
            test_targets(valid_tests) = idx;
        end
    end

    % Arrays to store the graph results
    accuracy_results = zeros(length(k_values), 1);
    time_results     = zeros(length(k_values), 1);

    h_wait = waitbar(0, 'Analysing MinHash performance...', 'Name', 'K Evaluation');
    
    % Execute tests
    for ki = 1:length(k_values)
        current_k = k_values(ki);
        waitbar(ki / length(k_values), h_wait, sprintf('Evaluating K = %d...', current_k));
        
        % Delete the temporary matrix to force rebuilding with the new K
        if isfile(fullfile(script_dir, 'data', 'temp_k_test.mat'))
            delete(fullfile(script_dir, 'data', 'temp_k_test.mat'));
        end
        
        tic;
        % minhash_build handles creating the hp and the matrix correctly
        temp_mat_path = fullfile(script_dir, 'data', 'temp_k_test.mat');
        evalc('[sig_mat, hp_generated] = minhash_build(lyrics, current_k, q, temp_mat_path);');
        build_time = toc;
        
        hits = 0;
        for t = 1:num_tests
            % Perform exact search in MinHash using the GENERATED parameters
            [top_idx, top_scores, ~, ~] = minhash_find_similar(test_queries{t}, sig_mat, hp_generated, titles, authors, q, 1);
            if ~isempty(top_idx) && top_scores(1) > 0 && top_idx(1) == test_targets(t)
                hits = hits + 1;
            end
        end
        
        accuracy_results(ki) = (hits / num_tests) * 100;
        time_results(ki)     = build_time;
    end
    
    close(h_wait);
    if isfile(fullfile(script_dir, 'data', 'temp_k_test.mat')), delete(fullfile(script_dir, 'data', 'temp_k_test.mat')); end

    figure('Name', 'Performance Analysis: Parameter K', 'Position', [100, 100, 900, 500]);
    
    % Subplot 1: Accuracy vs K
    subplot(1, 2, 1);
    plot(k_values, accuracy_results, '-o', 'LineWidth', 2, 'MarkerSize', 6, 'Color', [0 0.4470 0.7410], 'MarkerFaceColor', [0 0.4470 0.7410]);
    grid on;
    title('Accuracy vs. Number of Hashes (K)');
    xlabel('Value of K (Number of Hash Functions)');
    ylabel('Hit Rate (%)');
    ylim([0 100]);
    
    % Find the point where accuracy stabilises
    [max_acc, idx_max] = max(accuracy_results);
    best_k_acc = k_values(idx_max);
    hold on;
    plot(best_k_acc, max_acc, 'r*', 'MarkerSize', 10, 'LineWidth', 2);
    text(best_k_acc, max_acc - 5, sprintf(' Max: %.1f%% (K=%d)', max_acc, best_k_acc), 'Color', 'r', 'FontWeight', 'bold');
    
    % Subplot 2: Time vs K
    subplot(1, 2, 2);
    plot(k_values, time_results, '-s', 'LineWidth', 2, 'MarkerSize', 6, 'Color', [0.8500 0.3250 0.0980], 'MarkerFaceColor', [0.8500 0.3250 0.0980]);
    grid on;
    title('Computational Cost vs. Number of Hashes (K)');
    xlabel('Value of K (Number of Hash Functions)');
    ylabel('Matrix Construction Time (Seconds)');
end