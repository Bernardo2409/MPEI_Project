function [sig_matrix, hash_params] = minhash_build(lyrics, k, q, minhash_file)

    % Load cache if available
    if isfile(minhash_file)
        fprintf('[MinHash] Loading signatures from cache ''%s''...\n', minhash_file);
        data = load(minhash_file, 'sig_matrix', 'hash_params');
        sig_matrix  = data.sig_matrix;
        hash_params = data.hash_params;
        fprintf('[MinHash] Signatures loaded: matrix %dx%d.\n', ...
            size(sig_matrix, 1), size(sig_matrix, 2));
        return;
    end

    N = numel(lyrics);
    fprintf('[MinHash] Building %d signatures (k=%d, q=%d) for %d songs...\n', k, k, q, N);


    p = 2147483647; 
    rng(2000, 'twister'); 
    hash_params.a = uint64(randi([1, p-1], k, 1));
    hash_params.b = uint64(randi([0, p-1], k, 1));
    hash_params.p = uint64(p);

    sig_matrix = zeros(k, N);

    h = waitbar(0, 'Calculating MinHash signatures...', 'Name', 'MinHash Build');
    cleanup = onCleanup(@() (isgraphics(h) && close(h)));

    for i = 1:N
        if mod(i, 500) == 0
            waitbar(i / N, h, sprintf('MinHash: song %d/%d', i, N));
        end

        shingles = minhash_shingle(lyrics{i}, q);
        sig_matrix(:, i) = minhash_signature(shingles, hash_params);
    end

    folder = fileparts(minhash_file);
    if ~isempty(folder) && ~exist(folder, 'dir'), mkdir(folder); end
    save(minhash_file, 'sig_matrix', 'hash_params', '-v7.3');

    fprintf('[MinHash] Signature matrix built and saved.\n');
end
