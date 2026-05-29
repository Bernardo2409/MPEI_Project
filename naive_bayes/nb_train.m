function model = nb_train(lyrics, languages, alpha, min_word_count)

    if nargin < 3 || isempty(alpha) || nargin < 4 || isempty(min_word_count)
        run('config.m');
        if nargin < 3 || isempty(alpha),          alpha          = NB_LAPLACE_ALPHA; end
        if nargin < 4 || isempty(min_word_count), min_word_count = NB_MIN_WORD_COUNT; end
    end

    N = numel(lyrics);
    assert(numel(languages) == N, 'nb_train: lyrics and languages have different lengths.');

    fprintf('[NB] Training with %d songs...\n', N);

    tokens_all = cell(1, N);
    for i = 1:N
        entry = lyrics{i};
        if ischar(entry) || isstring(entry)
            % Raw string → tokenise
            tokens_all{i} = pre_processamento(char(entry));
        elseif iscell(entry)
            % Already a cell of tokens
            tokens_all{i} = entry;
        else
            tokens_all{i} = {};
        end
    end

    fprintf('[NB] Building vocabulary...\n');
    word_count_map = containers.Map('KeyType','char','ValueType','double');

    for i = 1:N
        toks = tokens_all{i};
        for j = 1:numel(toks)
            w = toks{j};
            if isKey(word_count_map, w)
                word_count_map(w) = word_count_map(w) + 1;
            else
                word_count_map(w) = 1;
            end
        end
    end

    all_words = keys(word_count_map);
    all_counts = cell2mat(values(word_count_map));
    vocab = all_words(all_counts >= min_word_count);
    vocab = sort(vocab);      
    V = numel(vocab);

    vocab_map = containers.Map(vocab, num2cell(1:V));

    fprintf('[NB] Vocabulary: %d words (min_count=%d).\n', V, min_word_count);

    classes = unique(languages(:));   % sorted cell array
    C = numel(classes);
    fprintf('[NB] %d languages found: %s\n', C, strjoin(classes, ', '));

    count_matrix = zeros(C, V);    % C classes x V words
    class_totals = zeros(C, 1);    % total number of tokens per class

    for i = 1:N
        c_idx = find(strcmp(classes, languages{i}));
        if isempty(c_idx), continue; end   % unknown language -> ignore

        class_totals(c_idx) = class_totals(c_idx) + 1;

        toks = tokens_all{i};
        for j = 1:numel(toks)
            w = toks{j};
            if isKey(vocab_map, w)
                v_idx = vocab_map(w);
                count_matrix(c_idx, v_idx) = count_matrix(c_idx, v_idx) + 1;
            end
        end
    end

    log_prior = log(class_totals / N);   

 
    token_totals_per_class = sum(count_matrix, 2);   
    denom = token_totals_per_class + alpha * V;       

    log_likelihood = log(bsxfun(@rdivide, count_matrix + alpha, denom));

    model.classes        = classes;
    model.log_prior      = log_prior;
    model.log_likelihood = log_likelihood;
    model.vocab          = vocab;
    model.vocab_map      = vocab_map;
    model.alpha          = alpha;
    model.V              = V;
    model.C              = C;

    fprintf('[NB] Training complete.\n');
end
