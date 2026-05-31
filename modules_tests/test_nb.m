% TEST_NB.m
% Script to test the accuracy of the Naive Bayes classifier with varying train/test ratios.

script_dir = fileparts(fileparts(mfilename('fullpath'))); % Get root dir
addpath(fullfile(script_dir, 'naive_bayes'));
addpath(fullfile(script_dir, 'loads'));
run(fullfile(script_dir, 'config.m'));

fprintf('--- Naive Bayes Test (Varying Ratios) ---\n');

% 1. Load data
fprintf('Loading data...\n');
full_data_path = fullfile(script_dir, DATA_FILE);
full_csv_path  = fullfile(script_dir, CSV_FILE);
[lyrics, ~, ~, languages] = load_data(NUM_SONGS, full_data_path, full_csv_path);

% 2. Pre-processing
fprintf('Pre-processing lyrics...\n');
processed_lyrics = cell(size(lyrics));
for i = 1:numel(lyrics)
    processed_lyrics{i} = pre_processamento(lyrics{i});
end

% 3. Varying Train/Test Ratio
ratios = 0.1:0.2:0.9;
results = struct('ratio', {}, 'accuracy', {}, 'precision', {}, 'recall', {}, 'f1', {});

N_total = numel(processed_lyrics);
rng(42, 'twister'); % Ensure reproducibility

for r = 1:numel(ratios)
    ratio = ratios(r);
    fprintf('\n--- Testing with Train Ratio: %.1f ---\n', ratio);
    
    perm = randperm(N_total);
    n_train = round(ratio * N_total);
    idx_train = perm(1:n_train);
    idx_test  = perm(n_train+1:end);

    % Train
    nb_model = nb_train(processed_lyrics(idx_train), languages(idx_train), NB_LAPLACE_ALPHA, NB_MIN_WORD_COUNT);

    % Evaluate
    metrics = nb_evaluate(nb_model, processed_lyrics(idx_test), languages(idx_test));
    
    results(r).ratio = ratio;
    results(r).accuracy = metrics.accuracy;
    results(r).precision = metrics.macro_precision;
    results(r).recall = metrics.macro_recall;
    results(r).f1 = metrics.macro_f1;
end

% 4. Final Summary Table
fprintf('\n========================================================================\n');
fprintf('  FINAL NAIVE BAYES SUMMARY (Varying Ratios)                            \n');
fprintf('========================================================================\n');
fprintf('  Ratio | Accuracy | Precision | Recall | F1 Score\n');
fprintf('  ------|----------|-----------|--------|---------\n');
for r = 1:numel(results)
    fprintf('   %.1f  |  %6.2f%% |   %7.4f | %6.4f | %8.4f\n', ...
        results(r).ratio, results(r).accuracy * 100, results(r).precision, ...
        results(r).recall, results(r).f1);
end
fprintf('========================================================================\n');
