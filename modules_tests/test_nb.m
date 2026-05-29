% TEST_NB.m
% Script to test the accuracy of the Naive Bayes classifier.

script_dir = fileparts(fileparts(mfilename('fullpath'))); % Get root dir
addpath(fullfile(script_dir, 'naive_bayes'));
addpath(fullfile(script_dir, 'loads'));
run(fullfile(script_dir, 'config.m'));

fprintf('--- Naive Bayes Test ---\n');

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

% 3. Train/Test Split
N_total = numel(processed_lyrics);
rng(42, 'twister'); % Ensure reproducibility
perm = randperm(N_total);
n_train = round(NB_TRAIN_RATIO * N_total);
idx_train = perm(1:n_train);
idx_test  = perm(n_train+1:end);

fprintf('Training set: %d samples\n', numel(idx_train));
fprintf('Test set: %d samples\n', numel(idx_test));

% 4. Train
fprintf('Training the model...\n');
nb_model = nb_train(processed_lyrics(idx_train), languages(idx_train), NB_LAPLACE_ALPHA, NB_MIN_WORD_COUNT);

% 5. Evaluate and show accuracy percentage
fprintf('\nEvaluating on the test set...\n');
metrics = nb_evaluate(nb_model, processed_lyrics(idx_test), languages(idx_test));

fprintf('\n======================================================\n');
fprintf('  FINAL NAIVE BAYES RESULT                            \n');
fprintf('======================================================\n');
fprintf('  Global Accuracy Rate: %.2f%%\n', metrics.accuracy * 100);
fprintf('======================================================\n');
