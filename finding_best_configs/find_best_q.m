function find_best_q(lyrics, titles, authors, k)
% FIND_BEST_Q Evaluates MinHash performance across different Shingle Lengths (q).

    script_dir = fileparts(fileparts(mfilename('fullpath'))); % Get root dir
    addpath(fullfile(script_dir, 'minhash'));
    addpath(fullfile(script_dir, 'loads'));

    if nargin < 4 
        run(fullfile(script_dir, 'config.m')); 
        k = MINHASH_K; 
    end
    
    if nargin < 3
        fprintf('No data provided. Loading default dataset...\n');
        full_data_path = fullfile(script_dir, DATA_FILE);
        full_csv_path  = fullfile(script_dir, CSV_FILE);
        [lyrics, titles, authors, ~] = load_data(NUM_SONGS, full_data_path, full_csv_path);
    end

    % Range of Q values to test
    q_values = 1:5;
    num_tests = 40; % Number of short excerpts to test
    
    fprintf('--- Q Parameter Analysis ---\n');
    fprintf('Testing %d values of Q (from %d to %d) with K=%d.\n', length(q_values), q_values(1), q_values(end), k);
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
    accuracy_results = zeros(length(q_values), 1);
    time_results     = zeros(length(q_values), 1);

    h_wait = waitbar(0, 'Analysing MinHash performance...', 'Name', 'Q Evaluation');
    
    % Execute tests
    for qi = 1:length(q_values)
        current_q = q_values(qi);
        waitbar(qi / length(q_values), h_wait, sprintf('Evaluating Q = %d...', current_q));
        
        temp_mat_path = fullfile(script_dir, 'data', 'temp_q_eval.mat');
        if isfile(temp_mat_path)
            delete(temp_mat_path);
        end
        
        tic;
        % minhash_build handles creating the hp and the matrix correctly
        evalc('[sig_mat, hp_generated] = minhash_build(lyrics, k, current_q, temp_mat_path);');
        build_time = toc;
        
        hits = 0;
        for t = 1:num_tests
            % Perform exact search in MinHash using the GENERATED parameters
            [top_idx, top_scores, ~, ~] = minhash_find_similar(test_queries{t}, sig_mat, hp_generated, titles, authors, current_q, 1);
            if ~isempty(top_idx) && top_scores(1) > 0 && top_idx(1) == test_targets(t)
                hits = hits + 1;
            end
        end
        
        accuracy_results(qi) = (hits / num_tests) * 100;
        time_results(qi)     = build_time;
    end
    
    close(h_wait);
    if isfile(temp_mat_path), delete(temp_mat_path); end

    figure('Name', 'Performance Analysis: Parameter Q', 'Position', [100, 100, 900, 500]);
    
    % Subplot 1: Accuracy vs Q
    subplot(1, 2, 1);
    plot(q_values, accuracy_results, '-o', 'LineWidth', 2, 'MarkerSize', 8, 'Color', [0 0.4470 0.7410], 'MarkerFaceColor', [0 0.4470 0.7410]);
    grid on;
    title('Accuracy vs. Shingle Length (Q)');
    xlabel('Value of Q (Words per Shingle)');
    ylabel('Hit Rate (%)');
    ylim([0 100]);
    xticks(q_values);
    
    % Subplot 2: Time vs Q
    subplot(1, 2, 2);
    plot(q_values, time_results, '-s', 'LineWidth', 2, 'MarkerSize', 8, 'Color', [0.8500 0.3250 0.0980], 'MarkerFaceColor', [0.8500 0.3250 0.0980]);
    grid on;
    title('Computational Cost vs. Shingle Length (Q)');
    xlabel('Value of Q (Words per Shingle)');
    ylabel('Matrix Construction Time (Seconds)');
    xticks(q_values);
end