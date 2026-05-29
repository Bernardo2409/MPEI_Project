function bf = bloom_build(titles, lyrics, n, k, bloom_file)

    % Load cache if it exists
    if isfile(bloom_file)
        fprintf('[Bloom] Loading filter from cache ''%s''...\n', bloom_file);
        data = load(bloom_file, 'bf');
        bf = data.bf;
        fprintf('[Bloom] Filter loaded (%d elements, n=%d, k=%d).\n', ...
            bf.count, bf.n, bf.k);
        return;
    end

    fprintf('[Bloom] Building Bloom Filter (n=%d, k=%d)...\n', n, k);
    bf = bloom_create(n, k);

    N = numel(titles);
    h = waitbar(0, 'Indexing songs in Bloom Filter...', 'Name', 'Bloom Build');
    cleanup = onCleanup(@() (isgraphics(h) && close(h)));

    for i = 1:N
        waitbar(i / N, h);

        % Index normalised title
        title_key = lower(strtrim(titles{i}));
        bf = bloom_insert(bf, title_key);

        tokens = pre_processamento(lyrics{i});
        for j = 1:numel(tokens)
            bf = bloom_insert(bf, tokens{j});
        end
    end

    % Save cache
    folder = fileparts(bloom_file);
    if ~isempty(folder) && ~exist(folder, 'dir'), mkdir(folder); end
    save(bloom_file, 'bf');

    fprintf('[Bloom] Filter built: %d elements indexed.\n', bf.count);

    % Theoretical false positive rate
    fpr = (1 - exp(-k * bf.count / n))^k;
    fprintf('[Bloom] Theoretical false positive rate: %.4f%%\n', fpr * 100);
end
