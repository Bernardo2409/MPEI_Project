function test_scalability(lyrics, titles, k, q)
% TEST_SCALABILITY Evaluates MinHash construction time and memory usage as the dataset grows.

    script_dir = fileparts(fileparts(mfilename('fullpath'))); % Get root dir
    addpath(fullfile(script_dir, 'minhash'));
    addpath(fullfile(script_dir, 'loads'));

    if nargin < 4 
        run(fullfile(script_dir, 'config.m')); 
        if nargin < 3, k = MINHASH_K; end
        if nargin < 4, q = MINHASH_SHINGLE_LEN; end
    end
    
    if nargin < 2
        fprintf('No data provided. Loading default dataset...\n');
        full_data_path = fullfile(script_dir, DATA_FILE);
        full_csv_path  = fullfile(script_dir, CSV_FILE);
        [lyrics, titles, ~, ~] = load_data(NUM_SONGS, full_data_path, full_csv_path);
    end

    % Base number of songs
    base_N = numel(titles);
    
    % Multipliers to simulate larger datasets (e.g., 1x, 2x, 4x, 8x the base size)
    multipliers = [1, 2, 4, 8, 16];
    
    % Prevent running out of memory during the test if base dataset is already huge
    if base_N * max(multipliers) > 50000
        multipliers = [1, 2, 4]; % Scale down the test if dataset is already massive
    end
    
    dataset_sizes = base_N * multipliers;

    fprintf('--- System Scalability Test ---\n');
    fprintf('Base dataset size: %d songs.\n', base_N);
    fprintf('Will test with sizes up to %d songs.\n', max(dataset_sizes));
    fprintf('Config: K=%d, Q=%d\n\n', k, q);

    time_results = zeros(length(multipliers), 1);
    mem_results  = zeros(length(multipliers), 1); % In Megabytes

    h_wait = waitbar(0, 'Running Scalability Test...', 'Name', 'System Limits');
    
    for i = 1:length(multipliers)
        mult = multipliers(i);
        target_N = dataset_sizes(i);
        waitbar(i / length(multipliers), h_wait, sprintf('Testing with %d songs...', target_N));
        fprintf('Testing dataset size: %d... ', target_N);
        
        % Artificially inflate the dataset
        test_lyrics = repmat(lyrics, mult, 1);
        test_titles = repmat(titles, mult, 1);
        
        % Ensure we only take exactly target_N (in case base_N is not a round number)
        test_lyrics = test_lyrics(1:target_N);
        test_titles = test_titles(1:target_N);

        temp_mat_path = fullfile(script_dir, 'data', 'temp_scale_eval.mat');
        if isfile(temp_mat_path)
            delete(temp_mat_path);
        end
        
        % Measure Time
        tic;
        evalc('[sig_mat, hp_generated] = minhash_build(test_lyrics, k, q, temp_mat_path);');
        build_time = toc;
        time_results(i) = build_time;
        
        % Measure Memory (Size of the signature matrix in RAM)
        % A double in MATLAB takes 8 bytes.
        % The matrix size is K rows by target_N columns.
        bytes_used = k * target_N * 8; 
        mem_mb = bytes_used / (1024 * 1024);
        mem_results(i) = mem_mb;
        
        fprintf('Time: %.2fs | RAM: %.2f MB\n', build_time, mem_mb);
    end
    
    close(h_wait);
    if isfile(temp_mat_path), delete(temp_mat_path); end

    % Plotting
    figure('Name', 'Scalability Analysis: Dataset Size', 'Position', [100, 100, 900, 500]);
    
    % Subplot 1: Time vs Size
    subplot(1, 2, 1);
    plot(dataset_sizes, time_results, '-o', 'LineWidth', 2, 'MarkerSize', 8, 'Color', [0 0.4470 0.7410], 'MarkerFaceColor', [0 0.4470 0.7410]);
    grid on;
    title('Construction Time vs. Dataset Size');
    xlabel('Number of Songs in Dataset');
    ylabel('MinHash Construction Time (Seconds)');
    
    % Subplot 2: Memory vs Size
    subplot(1, 2, 2);
    plot(dataset_sizes, mem_results, '-s', 'LineWidth', 2, 'MarkerSize', 8, 'Color', [0.8500 0.3250 0.0980], 'MarkerFaceColor', [0.8500 0.3250 0.0980]);
    grid on;
    title('RAM Usage vs. Dataset Size');
    xlabel('Number of Songs in Dataset');
    ylabel('Matrix Memory Footprint (MB)');
    
    % Extrapolation Prediction
    % Estimate time and memory for 1 Million songs based on the largest test
    predicted_N = 1000000;
    ratio = predicted_N / dataset_sizes(end);
    pred_time_hours = (time_results(end) * ratio) / 3600;
    pred_mem_gb = (mem_results(end) * ratio) / 1024;
    
    fprintf('\n--- Extrapolation for 1 Million Songs ---\n');
    fprintf('Estimated Construction Time: %.2f hours\n', pred_time_hours);
    fprintf('Estimated RAM usage for Matrix: %.2f GB\n', pred_mem_gb);
    fprintf('-----------------------------------------\n');
end