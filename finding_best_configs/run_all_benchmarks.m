% RUN_ALL_BENCHMARKS.m
% Master script to evaluate the optimal configuration for the MinHash module
% and test system scalability limits.

clc; clear; close all;

script_dir = fileparts(fileparts(mfilename('fullpath'))); % Get root dir
addpath(fullfile(script_dir, 'loads'));
addpath(fullfile(script_dir, 'minhash'));
run(fullfile(script_dir, 'config.m'));

fprintf('==================================================\n');
fprintf('       MPEI PROJECT: CONFIGURATION BENCHMARKS       \n');
fprintf('==================================================\n');
fprintf('Loading dataset for tests...\n');

full_data_path = fullfile(script_dir, DATA_FILE);
full_csv_path  = fullfile(script_dir, CSV_FILE);

% Load data once to be shared among tests
[lyrics, titles, authors, ~] = load_data(NUM_SONGS, full_data_path, full_csv_path);

fprintf('Dataset loaded: %d songs.\n', numel(titles));
fprintf('--------------------------------------------------\n');

while true
    fprintf('\nWhich benchmark would you like to run?\n');
    fprintf('  [1] Find Best K (Number of Hash Functions)\n');
    fprintf('  [2] Find Best Q (Shingle Length)\n');
    fprintf('  [3] Test Scalability (Time & RAM vs Dataset Size)\n');
    fprintf('  [0] Exit\n');
    
    choice = input('Enter your choice: ');
    
    switch choice
        case 1
            find_best_k(lyrics, titles, authors, MINHASH_SHINGLE_LEN);
        case 2
            find_best_q(lyrics, titles, authors, MINHASH_K);
        case 3
            test_scalability(lyrics, titles, MINHASH_K, MINHASH_SHINGLE_LEN);
        case 0
            fprintf('Exiting benchmarks...\n');
            break;
        otherwise
            fprintf('Invalid choice. Try again.\n');
    end
end