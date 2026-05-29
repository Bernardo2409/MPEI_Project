% TEST_NB.m
% Script para testar a exatidão (accuracy) do classificador Naïve Bayes.

script_dir = fileparts(mfilename('fullpath'));
addpath(fullfile(script_dir, 'naive_bayes'));
run(fullfile(script_dir, 'config.m'));

fprintf('--- Teste do Naïve Bayes ---\n');

% 1. Carregar dados
fprintf('A carregar dados...\n');
full_data_path = fullfile(script_dir, DATA_FILE);
full_csv_path  = fullfile(script_dir, CSV_FILE);
[lyrics, ~, ~, languages] = load_data_full(NUM_SONGS, full_data_path, full_csv_path);

% 2. Pre-processamento
fprintf('A pré-processar letras...\n');
processed_lyrics = cell(size(lyrics));
for i = 1:numel(lyrics)
    processed_lyrics{i} = pre_processamento(lyrics{i});
end

% 3. Divisão Treino/Teste
N_total = numel(processed_lyrics);
rng(42, 'twister'); % Garantir reprodutibilidade
perm = randperm(N_total);
n_train = round(NB_TRAIN_RATIO * N_total);
idx_train = perm(1:n_train);
idx_test  = perm(n_train+1:end);

fprintf('Conjunto de treino: %d amostras\n', numel(idx_train));
fprintf('Conjunto de teste: %d amostras\n', numel(idx_test));

% 4. Treinar
fprintf('A treinar o modelo...\n');
nb_model = nb_train(processed_lyrics(idx_train), languages(idx_train), NB_LAPLACE_ALPHA, NB_MIN_WORD_COUNT);

% 5. Avaliar e mostrar percentagem de acerto
fprintf('\nA avaliar no conjunto de teste...\n');
metrics = nb_evaluate(nb_model, processed_lyrics(idx_test), languages(idx_test));

fprintf('\n======================================================\n');
fprintf('  RESULTADO FINAL DO NAÏVE BAYES                      \n');
fprintf('======================================================\n');
fprintf('  Percentagem de Acerto Global (Accuracy): %.2f%%\n', metrics.accuracy * 100);
fprintf('======================================================\n');
