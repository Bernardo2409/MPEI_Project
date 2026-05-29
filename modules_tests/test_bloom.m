% TEST_BLOOM.m
% Script to test the accuracy (False Positives/Negatives) of the Bloom Filter.

script_dir = fileparts(fileparts(mfilename('fullpath'))); % Get root dir
addpath(fullfile(script_dir, 'bloom_filter'));
addpath(fullfile(script_dir, 'loads'));
run(fullfile(script_dir, 'config.m'));

fprintf('--- Bloom Filter Test ---\n');

% 1. Load data
fprintf('Loading data...\n');
full_data_path = fullfile(script_dir, DATA_FILE);
full_csv_path  = fullfile(script_dir, CSV_FILE);
[lyrics, titles, ~, ~] = load_data(NUM_SONGS, full_data_path, full_csv_path);

% Extract and process all words to have a ground truth of what is in the filter
fprintf('Extracting words from dataset...\n');
known_words = {};
for i = 1:numel(lyrics)
    tokens = pre_processamento(lyrics{i});
    known_words = [known_words, tokens]; %#ok<AGROW>
end
known_words = unique(known_words);

% 2. Build / Load Filter
full_bloom_path = fullfile(script_dir, 'bloom_filter', 'bloom_test.mat'); % Use temporary test file
fprintf('Building test Bloom Filter...\n');
if isfile(full_bloom_path), delete(full_bloom_path); end
bf = bloom_build(titles, lyrics, BLOOM_N, BLOOM_K, full_bloom_path);

% 3. Test False Negatives (Words that MUST be in the filter)
fprintf('\n[Test 1] False Negatives (0%% expected)...\n');
n_test_known = min(1000, numel(known_words));
test_known = known_words(1:n_test_known);

fn_count = 0;
tp_count = 0;
for i = 1:n_test_known
    if bloom_query(bf, test_known{i})
        tp_count = tp_count + 1;
    else
        fn_count = fn_count + 1;
    end
end
fn_rate = (fn_count / n_test_known) * 100;
fprintf('  Verified: %d known tokens\n', n_test_known);
fprintf('  True Positives (Hits)     : %d\n', tp_count);
fprintf('  False Negatives (Misses)  : %d (%.2f%%)\n', fn_count, fn_rate);

% 4. Test False Positives (Randomly generated words that SHOULD NOT be there)
fprintf('\n[Test 2] False Positives...\n');
n_test_unknown = 1000;
test_unknown = cell(1, n_test_unknown);
rng(42, 'twister');
for i = 1:n_test_unknown
    % Generate random 10-character string (a-z)
    random_str = char(randi([97, 122], 1, 10));
    test_unknown{i} = random_str;
end

fp_count = 0;
tn_count = 0;
for i = 1:n_test_unknown
    % Ensure that by sheer bad luck the generated string doesn't exist in the dataset
    if ~ismember(test_unknown{i}, known_words)
        if bloom_query(bf, test_unknown{i})
            fp_count = fp_count + 1;
        else
            tn_count = tn_count + 1;
        end
    else
        % If it happens to exist, we count it as a "True Positive" and it doesn't affect FPR
        % (highly unlikely for random 10-char strings)
    end
end

fp_rate = (fp_count / n_test_unknown) * 100;
fprintf('  Verified: %d completely new tokens\n', n_test_unknown);
fprintf('  True Negatives (Hits)     : %d\n', tn_count);
fprintf('  False Positives (Misses)  : %d (%.2f%%)\n', fp_count, fp_rate);

fprintf('\n======================================================\n');
fprintf('  FINAL BLOOM FILTER RESULT                           \n');
fprintf('======================================================\n');
fprintf('  False Negative Rate (FNR) : %.2f%% (Expected 0%%)\n', fn_rate);
fprintf('  False Positive Rate (FPR) : %.2f%%\n', fp_rate);
fprintf('======================================================\n');

% Clean up test file
if isfile(full_bloom_path), delete(full_bloom_path); end
