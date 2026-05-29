clc; clear; close all;

script_dir = fileparts(mfilename('fullpath'));

addpath(fullfile(script_dir, 'naive_bayes'));
addpath(fullfile(script_dir, 'bloom_filter'));
addpath(fullfile(script_dir, 'minhash'));

run(fullfile(script_dir, 'config.m'));

fprintf(' Loading Data...\n');

full_data_path = fullfile(script_dir, DATA_FILE);
full_csv_path  = fullfile(script_dir, CSV_FILE);

[lyrics, titles, authors, languages] = ...
    load_data_full(NUM_SONGS, full_data_path, full_csv_path);

assert(~isempty(lyrics), '0 songs loaded.');
assert(numel(lyrics) == numel(titles) && numel(titles) == numel(authors), ...
    'Inconsistent Data: lyrics, titles and authors with different length.');

fprintf('\nData Ready: %d songs from %d distinct artists.\n', ...
    numel(titles), numel(unique(authors)));

% Language statistics
unique_langs = unique(languages);
fprintf('Languages found: %d\n', numel(unique_langs));
for lg = unique_langs'
    cnt = sum(strcmp(languages, lg{1}));
    fprintf('  %-15s  %d songs (%.1f%%)\n', lg{1}, cnt, 100*cnt/numel(languages));
end

fprintf(' Pre-processing \n');

processed_lyrics_file = fullfile(script_dir, 'data/processed_lyrics.mat');

if isfile(processed_lyrics_file)
    fprintf('Loading pre-processed lyrics from cache...\n');
    tmp = load(processed_lyrics_file, 'processed_lyrics');
    processed_lyrics = tmp.processed_lyrics;
    fprintf('  %d lyrics loaded.\n', numel(processed_lyrics));
else
    fprintf('Pre-processing %d lyrics...\n', numel(lyrics));
    processed_lyrics = cell(size(lyrics));
    num_loaded = numel(lyrics);

    h_wait_prep = waitbar(0, 'Processing lyrics...', 'Name', 'Pre-processing');

    for i = 1:num_loaded
        waitbar(i / num_loaded, h_wait_prep);
        processed_lyrics{i} = pre_processamento(lyrics{i});
    end

    close(h_wait_prep);

    % Save processed lyrics cache
    folder = fileparts(processed_lyrics_file);
    if ~isempty(folder) && ~exist(folder, 'dir'), mkdir(folder); end
    save(processed_lyrics_file, 'processed_lyrics');

    fprintf('Pre-processing completed for %d songs.\n', num_loaded);
end

fprintf(' Naive-Bayes (Language)\n');

% Extract only the file name, ignoring the "data/" coming from config
[~, nb_name, nb_ext] = fileparts(NB_MODEL_FILE); 
full_nb_path = fullfile(script_dir, 'naive_bayes', [nb_name, nb_ext]);

if isfile(full_nb_path)
    fprintf('[NB] Loading model from cache ''%s''...\n', full_nb_path);
    tmp = load(full_nb_path, 'nb_model');
    nb_model = tmp.nb_model;
    fprintf('[NB] Model loaded: %d classes, vocabulary of %d words.\n', ...
        nb_model.C, nb_model.V);
else
    % Split into train / test
    N_total = numel(processed_lyrics);
    rng(42, 'twister');
    perm      = randperm(N_total);
    n_train   = round(NB_TRAIN_RATIO * N_total);
    idx_train = perm(1:n_train);
    idx_test  = perm(n_train+1:end);

    fprintf('[NB] Train: %d | Test: %d\n', numel(idx_train), numel(idx_test));

    % Train
    nb_model = nb_train( ...
        processed_lyrics(idx_train), ...
        languages(idx_train), ...
        NB_LAPLACE_ALPHA, ...
        NB_MIN_WORD_COUNT);

    % Evaluate on test set
    fprintf('[NB] Evaluating on the test set...\n');
    metrics = nb_evaluate(nb_model, processed_lyrics(idx_test), languages(idx_test));

    % Save model to cache
    folder = fileparts(full_nb_path);
    if ~isempty(folder) && ~exist(folder, 'dir'), mkdir(folder); end
    save(full_nb_path, 'nb_model', 'metrics');
    fprintf('[NB] Model saved in ''%s''.\n', full_nb_path);
end

fprintf(' Bloom Filter\n');

% Extract only the file name, ignoring the "data/" coming from config
[~, bloom_name, bloom_ext] = fileparts(BLOOM_FILE);
full_bloom_path = fullfile(script_dir, 'bloom_filter', [bloom_name, bloom_ext]);

bloom_filter = bloom_build(titles, lyrics, BLOOM_N, BLOOM_K, full_bloom_path);

% Quick sanity check
fprintf('[Bloom] Sanity check (10 titles from dataset)...\n');
n_test_bloom = min(10, numel(titles));
fp_count = 0;
fn_count = 0;
for i = 1:n_test_bloom
    key = lower(strtrim(titles{i}));
    [res, ~] = bloom_query(bloom_filter, key);
    if ~res
        fn_count = fn_count + 1;
        fprintf('  FALSE NEGATIVE : %s\n', key);
    end
end
fprintf('[Bloom] False negatives: %d (should be 0)\n', fn_count);

fprintf(' MinHash\n');

% Extract only the file name, ignoring the "data/" coming from config
[~, mh_name, mh_ext] = fileparts(MINHASH_FILE);
full_minhash_path = fullfile(script_dir, 'minhash', [mh_name, mh_ext]);

[sig_matrix, hash_params] = minhash_build(lyrics, MINHASH_K, MINHASH_SHINGLE_LEN, full_minhash_path);

fprintf('  Menu \n');

escolha = input('Do you want to (1) Run Accuracy Test or (2) Open Song Finder? [1/2]: ');

if escolha == 1
    num_t = input('How many tests do you want to run? (e.g., 20): ');
    top_n_val = input('How many Top N results do you want to see per test? (e.g., 10): ');
    
    fprintf('The current shingle length (q) is %d.\n', MINHASH_SHINGLE_LEN);
    q_choice = input('What shingle length (q) to test? (Recommended: 2, 3 or 4): ');
    
    test_accuracy(sig_matrix, hash_params, titles, authors, lyrics, q_choice, num_t, top_n_val, MINHASH_SHINGLE_LEN);
else
    song_finder(nb_model, bloom_filter, sig_matrix, hash_params, ...
                titles, authors, languages, MINHASH_SHINGLE_LEN, 5);
end
