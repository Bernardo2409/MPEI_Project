clc; clear; close all;

% =========================================================================
%  SONG FINDER — main.m
%  Pipeline completo:
%    1. Carregar dados (com coluna de idioma do dataset Genius)
%    2. Pré-processar letras
%    3. Treinar / carregar Naïve Bayes (classificação de idioma)
%    4. Construir / carregar Bloom Filter (indexação rápida)
%    5. Construir / carregar assinaturas MinHash (similaridade de letras)
%    6. Interface interativa song_finder()
% =========================================================================

script_dir = fileparts(mfilename('fullpath'));

% --- Adicionar as novas pastas ao path do MATLAB ---
addpath(fullfile(script_dir, 'naive_bayes'));
addpath(fullfile(script_dir, 'bloom_filter'));
addpath(fullfile(script_dir, 'minhash'));
% ---------------------------------------------------

run(fullfile(script_dir, 'config.m'));

% -------------------------------------------------------------------------
% 1. CARREGAR DADOS
% -------------------------------------------------------------------------
fprintf('\n════════════════════════════════════════\n');
fprintf('  FASE 1 — CARREGAMENTO DE DADOS\n');
fprintf('════════════════════════════════════════\n');

full_data_path = fullfile(script_dir, DATA_FILE);
full_csv_path  = fullfile(script_dir, CSV_FILE);

[lyrics, titles, authors, languages] = ...
    load_data_full(NUM_SONGS, full_data_path, full_csv_path);

assert(~isempty(lyrics), '0 canções carregadas.');
assert(numel(lyrics) == numel(titles) && numel(titles) == numel(authors), ...
    'Dados inconsistentes: lyrics, titles e authors têm tamanhos diferentes.');

fprintf('\nDados prontos: %d canções de %d artistas distintos.\n', ...
    numel(titles), numel(unique(authors)));

% Estatísticas de idioma
unique_langs = unique(languages);
fprintf('Idiomas encontrados: %d\n', numel(unique_langs));
for lg = unique_langs'
    cnt = sum(strcmp(languages, lg{1}));
    fprintf('  %-15s  %d canções (%.1f%%)\n', lg{1}, cnt, 100*cnt/numel(languages));
end

% -------------------------------------------------------------------------
% 2. PRÉ-PROCESSAMENTO
% -------------------------------------------------------------------------
fprintf('\n════════════════════════════════════════\n');
fprintf('  FASE 2 — PRÉ-PROCESSAMENTO\n');
fprintf('════════════════════════════════════════\n');

processed_lyrics_file = fullfile(script_dir, 'data/processed_lyrics.mat');

if isfile(processed_lyrics_file)
    fprintf('A carregar letras pré-processadas de cache...\n');
    tmp = load(processed_lyrics_file, 'processed_lyrics');
    processed_lyrics = tmp.processed_lyrics;
    fprintf('  %d letras carregadas.\n', numel(processed_lyrics));
else
    fprintf('A pré-processar %d letras...\n', numel(lyrics));
    processed_lyrics = cell(size(lyrics));
    num_loaded = numel(lyrics);

    h_wait_prep = waitbar(0, 'A processar letras...', 'Name', 'Pré-processamento');

    for i = 1:num_loaded
        waitbar(i / num_loaded, h_wait_prep);
        processed_lyrics{i} = pre_processamento(lyrics{i});
    end

    close(h_wait_prep);

    % Guardar cache das letras processadas
    folder = fileparts(processed_lyrics_file);
    if ~isempty(folder) && ~exist(folder, 'dir'), mkdir(folder); end
    save(processed_lyrics_file, 'processed_lyrics');

    fprintf('Pré-processamento concluído para %d canções.\n', num_loaded);
end

% -------------------------------------------------------------------------
% 3. NAÏVE BAYES — Classificador de Idioma
% -------------------------------------------------------------------------
fprintf('\n════════════════════════════════════════\n');
fprintf('  FASE 3 — NAÏVE BAYES (Idioma)\n');
fprintf('════════════════════════════════════════\n');

% Extrair apenas o nome do ficheiro, ignorando o "data/" que vem do config
[~, nb_name, nb_ext] = fileparts(NB_MODEL_FILE); 
full_nb_path = fullfile(script_dir, 'naive_bayes', [nb_name, nb_ext]);

if isfile(full_nb_path)
    fprintf('[NB] A carregar modelo de cache ''%s''...\n', full_nb_path);
    tmp = load(full_nb_path, 'nb_model');
    nb_model = tmp.nb_model;
    fprintf('[NB] Modelo carregado: %d classes, vocabulário de %d palavras.\n', ...
        nb_model.C, nb_model.V);
else
    % Dividir em treino / teste
    N_total = numel(processed_lyrics);
    rng(42, 'twister');
    perm      = randperm(N_total);
    n_train   = round(NB_TRAIN_RATIO * N_total);
    idx_train = perm(1:n_train);
    idx_test  = perm(n_train+1:end);

    fprintf('[NB] Treino: %d | Teste: %d\n', numel(idx_train), numel(idx_test));

    % Treinar
    nb_model = nb_train( ...
        processed_lyrics(idx_train), ...
        languages(idx_train), ...
        NB_LAPLACE_ALPHA, ...
        NB_MIN_WORD_COUNT);

    % Avaliar no conjunto de teste
    fprintf('[NB] A avaliar no conjunto de teste...\n');
    metrics = nb_evaluate(nb_model, processed_lyrics(idx_test), languages(idx_test));

    % Guardar modelo em cache
    folder = fileparts(full_nb_path);
    if ~isempty(folder) && ~exist(folder, 'dir'), mkdir(folder); end
    save(full_nb_path, 'nb_model', 'metrics');
    fprintf('[NB] Modelo guardado em ''%s''.\n', full_nb_path);
end

% -------------------------------------------------------------------------
% 4. BLOOM FILTER — Indexação Rápida
% -------------------------------------------------------------------------
fprintf('\n════════════════════════════════════════\n');
fprintf('  FASE 4 — BLOOM FILTER\n');
fprintf('════════════════════════════════════════\n');

% Extrair apenas o nome do ficheiro, ignorando o "data/" que vem do config
[~, bloom_name, bloom_ext] = fileparts(BLOOM_FILE);
full_bloom_path = fullfile(script_dir, 'bloom_filter', [bloom_name, bloom_ext]);

bloom_filter = bloom_build(titles, lyrics, BLOOM_N, BLOOM_K, full_bloom_path);

% Teste rápido de sanidade
fprintf('[Bloom] Teste de sanidade (10 títulos do dataset)...\n');
n_test_bloom = min(10, numel(titles));
fp_count = 0;
fn_count = 0;
for i = 1:n_test_bloom
    key = lower(strtrim(titles{i}));
    [res, ~] = bloom_query(bloom_filter, key);
    if ~res
        fn_count = fn_count + 1;
        fprintf('  FALSO NEGATIVO (impossível!): %s\n', key);
    end
end
fprintf('[Bloom] Falsos negativos: %d (deve ser 0)\n', fn_count);

% -------------------------------------------------------------------------
% 5. MINHASH — Assinaturas de Similaridade
% -------------------------------------------------------------------------
fprintf('\n════════════════════════════════════════\n');
fprintf('  FASE 5 — MINHASH\n');
fprintf('════════════════════════════════════════\n');

% Extrair apenas o nome do ficheiro, ignorando o "data/" que vem do config
[~, mh_name, mh_ext] = fileparts(MINHASH_FILE);
full_minhash_path = fullfile(script_dir, 'minhash', [mh_name, mh_ext]);

[sig_matrix, hash_params] = minhash_build(lyrics, MINHASH_K, MINHASH_SHINGLE_LEN, full_minhash_path);

% -------------------------------------------------------------------------
% 6. INTERFACE INTERATIVA OU TESTE
% -------------------------------------------------------------------------
fprintf('\n════════════════════════════════════════\n');
fprintf('  FASE 6 — TESTE E INTERFACE\n');
fprintf('════════════════════════════════════════\n');

escolha = input('Deseja (1) Correr Teste de Precisão ou (2) Abrir Song Finder? [1/2]: ');

if escolha == 1
    num_t = input('Quantos testes deseja realizar? (ex: 20): ');
    top_n_val = input('Quantos resultados Top N deseja ver por teste? (ex: 10): ');
    test_accuracy(sig_matrix, hash_params, titles, authors, lyrics, MINHASH_SHINGLE_LEN, num_t, top_n_val);
else
    song_finder(nb_model, bloom_filter, sig_matrix, hash_params, ...
                titles, authors, languages, MINHASH_SHINGLE_LEN, 5);
end