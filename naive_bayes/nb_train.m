function model = nb_train(lyrics, languages, alpha, min_word_count)
% NB_TRAIN  Treina um classificador Naïve Bayes multinomial para classificação
%           de idioma a partir de letras de músicas (Bag-of-Words).
%
% Entradas:
%   lyrics         - cell array (1×N) com as letras já pré-processadas (tokens)
%                    OU cell array (1×N) com strings brutas (serão tokenizadas aqui)
%   languages      - cell array (1×N) com o idioma de cada canção (string)
%   alpha          - parâmetro de suavização de Laplace  (default: 1)
%   min_word_count - mínimo de ocorrências totais para incluir palavra no vocabulário
%                    (default: 3)
%
% Saída:
%   model  - struct com os seguintes campos:
%     .classes       - cell array com os nomes das classes (idiomas únicos)
%     .log_prior     - vetor (C×1) com log P(classe)
%     .log_likelihood- matriz (C×V) com log P(palavra | classe), Laplace
%     .vocab         - cell array (1×V) com o vocabulário
%     .vocab_map     - containers.Map  palavra → índice no vocabulário

    % -----------------------------------------------------------------
    % 0. Defaults
    % -----------------------------------------------------------------
    if nargin < 3 || isempty(alpha),          alpha          = 1; end
    if nargin < 4 || isempty(min_word_count), min_word_count = 3; end

    N = numel(lyrics);
    assert(numel(languages) == N, 'nb_train: lyrics e languages têm tamanhos diferentes.');

    fprintf('[NB] A treinar com %d canções...\n', N);

    % -----------------------------------------------------------------
    % 1. Tokenizar se necessário (aceitar strings brutas ou tokens já prontos)
    % -----------------------------------------------------------------
    tokens_all = cell(1, N);
    for i = 1:N
        entry = lyrics{i};
        if ischar(entry) || isstring(entry)
            % String bruta → tokenizar
            tokens_all{i} = pre_processamento(char(entry));
        elseif iscell(entry)
            % Já é uma cell de tokens
            tokens_all{i} = entry;
        else
            tokens_all{i} = {};
        end
    end

    % -----------------------------------------------------------------
    % 2. Construir vocabulário global com filtro de frequência mínima
    % -----------------------------------------------------------------
    fprintf('[NB] A construir vocabulário...\n');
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

    % Filtrar por frequência mínima
    all_words = keys(word_count_map);
    all_counts = cell2mat(values(word_count_map));
    vocab = all_words(all_counts >= min_word_count);
    vocab = sort(vocab);          % ordem determinística
    V = numel(vocab);

    % Map palavra → índice
    vocab_map = containers.Map(vocab, num2cell(1:V));

    fprintf('[NB] Vocabulário: %d palavras (min_count=%d).\n', V, min_word_count);

    % -----------------------------------------------------------------
    % 3. Classes
    % -----------------------------------------------------------------
    classes = unique(languages(:));   % cell array ordenado
    C = numel(classes);
    fprintf('[NB] %d idiomas encontrados: %s\n', C, strjoin(classes, ', '));

    % -----------------------------------------------------------------
    % 4. Contar ocorrências por classe
    %    count_matrix(c, v) = nº de ocorrências da palavra v na classe c
    % -----------------------------------------------------------------
    count_matrix = zeros(C, V);    % C classes × V palavras
    class_totals = zeros(C, 1);    % nº total de tokens por classe (para prior)

    for i = 1:N
        c_idx = find(strcmp(classes, languages{i}));
        if isempty(c_idx), continue; end   % idioma desconhecido → ignorar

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

    % -----------------------------------------------------------------
    % 5. Log-prior:  log P(classe) = log(N_c / N)
    % -----------------------------------------------------------------
    log_prior = log(class_totals / N);   % C×1

    % -----------------------------------------------------------------
    % 6. Log-likelihood com suavização de Laplace:
    %    log P(w | c) = log( (count(w,c) + α) / (Σ_w count(w,c) + α*V) )
    % -----------------------------------------------------------------
    token_totals_per_class = sum(count_matrix, 2);   % C×1
    denom = token_totals_per_class + alpha * V;       % C×1

    % Broadcasting: (count_matrix + alpha) ./ denom  [C×V]
    log_likelihood = log(bsxfun(@rdivide, count_matrix + alpha, denom));

    % -----------------------------------------------------------------
    % 7. Empacotar modelo
    % -----------------------------------------------------------------
    model.classes        = classes;
    model.log_prior      = log_prior;
    model.log_likelihood = log_likelihood;
    model.vocab          = vocab;
    model.vocab_map      = vocab_map;
    model.alpha          = alpha;
    model.V              = V;
    model.C              = C;

    fprintf('[NB] Treino concluído.\n');
end
