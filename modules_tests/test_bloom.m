function test_bloom(bf_original, titles)
% TEST_BLOOM Quick sanity check for main.m AND computational time analysis.

    script_dir = fileparts(fileparts(mfilename('fullpath')));
    addpath(fullfile(script_dir, 'bloom_filter'));
    addpath(fullfile(script_dir, 'loads'));

    % If called without arguments (e.g. hitting 'Run' in editor)
    if nargin < 2
        fprintf('No Bloom Filter provided. Generating a temporary one for testing...\n');
        run(fullfile(script_dir, 'config.m'));
        full_data_path = fullfile(script_dir, DATA_FILE);
        full_csv_path  = fullfile(script_dir, CSV_FILE);
        [lyrics, titles, ~, ~] = load_data(NUM_SONGS, full_data_path, full_csv_path);
        
        tmp_path = fullfile(script_dir, 'data', 'tmp_bloom.mat');
        if isfile(tmp_path), delete(tmp_path); end
        bf_original = bloom_build(titles, lyrics, BLOOM_N, BLOOM_K, tmp_path);
        if isfile(tmp_path), delete(tmp_path); end
    end

    % 1. Sanity Check for main.m
    fprintf('  [Bloom Sanity Check] Verifying inserted titles...\n');
    n_test = min(5, numel(titles));
    hits = 0;
    for i = 1:n_test
        tokens = pre_processamento(titles{i});
        all_found = true;
        for j = 1:numel(tokens)
            if ~bloom_query(bf_original, tokens{j})
                all_found = false;
                break;
            end
        end
        if all_found, hits = hits + 1; end
    end
    fprintf('  [Bloom Sanity Check] %d/%d test titles successfully found.\n', hits, n_test);

    % 2. Ask user if they want to run the time analysis
    escolha = input('\nDo you want to run the Bloom Filter Time Analysis (Varying K)? [y/N]: ', 's');
    if ~strcmpi(escolha, 'y')
        return;
    end

    % 3. Full Time Analysis
    script_dir = fileparts(fileparts(mfilename('fullpath')));
    addpath(fullfile(script_dir, 'bloom_filter'));
    addpath(fullfile(script_dir, 'loads'));
    run(fullfile(script_dir, 'config.m'));

    fprintf('\n--- Bloom Filter Test (Varying k) ---\n');
    fprintf('Loading data...\n');
    full_data_path = fullfile(script_dir, DATA_FILE);
    full_csv_path  = fullfile(script_dir, CSV_FILE);
    [lyrics, titles, ~, ~] = load_data(NUM_SONGS, full_data_path, full_csv_path);

    ks = 3:15;
    time_cost = zeros(size(ks)); 
    fpr_theory = zeros(size(ks));

    for i = 1:numel(ks)
        k = ks(i);
        fprintf('Testing k = %d...\n', k);
        full_bloom_path = fullfile(script_dir, 'bloom_filter', 'bloom_test_time.mat');
        if isfile(full_bloom_path), delete(full_bloom_path); end
        
        % Measure computational time for building the filter
        tic;
        bf = bloom_build(titles, lyrics, BLOOM_N, k, full_bloom_path);
        time_cost(i) = toc;
        
        % Get theoretical FPR (percentage)
        % The formula is: (1 - exp(-k * n_elements / n_bits))^k * 100
        fpr_theory(i) = (1 - exp(-k * bf.count / bf.n))^k * 100;
        
        fprintf('  Time: %.3fs | Theoretical FPR: %.4f%%\n', time_cost(i), fpr_theory(i));
        if isfile(full_bloom_path), delete(full_bloom_path); end
    end

    figure('Name', 'Bloom Filter Optimization Analysis', 'Position', [100, 100, 700, 700]);
    
    % Plot 1: Construction Time
    subplot(2, 1, 1);
    plot(ks, time_cost, 'g-s', 'LineWidth', 2, 'MarkerSize', 6, 'MarkerFaceColor', 'g');
    grid on;
    xlabel('Number of Hash Functions (k)');
    ylabel('Construction Time (Seconds)');
    title('Computational Cost (Time vs K)');

    % Plot 2: Theoretical False Positive Rate
    subplot(2, 1, 2);
    plot(ks, fpr_theory, 'r-o', 'LineWidth', 2, 'MarkerSize', 6, 'MarkerFaceColor', 'r');
    grid on;
    xlabel('Number of Hash Functions (k)');
    ylabel('False Positive Rate (%)');
    title('Theoretical False Positive Rate vs K');

    fprintf('\n===================================================\n');
    fprintf('  BLOOM FILTER SUMMARY (Time & FPR Analysis)      \n');
    fprintf('===================================================\n');
    fprintf('  k  | Build Time (s)\n');
    fprintf(' ----|----------------|----------------------------\n');
    for i = 1:numel(ks)
        fprintf('  %2d |   %8.3f', ks(i), time_cost(i));
    end
    fprintf('===================================================\n');
end