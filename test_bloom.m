% TEST_BLOOM.m
% Script para testar a exatidão (False Positives/Negatives) do Bloom Filter.

script_dir = fileparts(mfilename('fullpath'));
addpath(fullfile(script_dir, 'bloom_filter'));
run(fullfile(script_dir, 'config.m'));

fprintf('--- Teste do Bloom Filter ---\n');

% 1. Carregar dados
fprintf('A carregar dados...\n');
full_data_path = fullfile(script_dir, DATA_FILE);
full_csv_path  = fullfile(script_dir, CSV_FILE);
[lyrics, titles, ~, ~] = load_data_full(NUM_SONGS, full_data_path, full_csv_path);

% Extrair e processar todas as palavras para ter um ground truth do que está no filtro
fprintf('A extrair palavras do dataset...\n');
known_words = {};
for i = 1:numel(lyrics)
    tokens = pre_processamento(lyrics{i});
    known_words = [known_words, tokens]; %#ok<AGROW>
end
known_words = unique(known_words);

% 2. Construir / Carregar Filtro
full_bloom_path = fullfile(script_dir, 'bloom_filter', 'bloom_test.mat'); % Usar ficheiro de teste temporário
fprintf('A construir Bloom Filter de teste...\n');
if isfile(full_bloom_path), delete(full_bloom_path); end
bf = bloom_build(titles, lyrics, BLOOM_N, BLOOM_K, full_bloom_path);

% 3. Testar Falsos Negativos (Palavras que DEVEM estar no filtro)
fprintf('\n[Teste 1] Falsos Negativos (0%% esperado)...\n');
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
fprintf('  Verificados: %d tokens conhecidos\n', n_test_known);
fprintf('  Verdadeiros Positivos (Acertos): %d\n', tp_count);
fprintf('  Falsos Negativos (Falhas)      : %d (%.2f%%)\n', fn_count, fn_rate);

% 4. Testar Falsos Positivos (Palavras geradas aleatoriamente que NÃO DEVEM estar)
fprintf('\n[Teste 2] Falsos Positivos...\n');
n_test_unknown = 1000;
test_unknown = cell(1, n_test_unknown);
rng(42, 'twister');
for i = 1:n_test_unknown
    % Gerar string aleatória de 10 caracteres (a-z)
    random_str = char(randi([97, 122], 1, 10));
    test_unknown{i} = random_str;
end

fp_count = 0;
tn_count = 0;
for i = 1:n_test_unknown
    % Garantir que por muito azar a string gerada não existe no dataset
    if ~ismember(test_unknown{i}, known_words)
        if bloom_query(bf, test_unknown{i})
            fp_count = fp_count + 1;
        else
            tn_count = tn_count + 1;
        end
    else
        % Se por acaso existir, damos como "True Positive" e não afeta FPR
        % (muito improvável para strings aleatórias de 10 chars)
    end
end

fp_rate = (fp_count / n_test_unknown) * 100;
fprintf('  Verificados: %d tokens completamente novos\n', n_test_unknown);
fprintf('  Verdadeiros Negativos (Acertos): %d\n', tn_count);
fprintf('  Falsos Positivos (Falhas)      : %d (%.2f%%)\n', fp_count, fp_rate);

fprintf('\n======================================================\n');
fprintf('  RESULTADO FINAL DO BLOOM FILTER                     \n');
fprintf('======================================================\n');
fprintf('  Taxa de Falsos Negativos (FNR) : %.2f%% (Esperado 0%%)\n', fn_rate);
fprintf('  Taxa de Falsos Positivos (FPR) : %.2f%%\n', fp_rate);
fprintf('======================================================\n');

% Limpar ficheiro de teste
if isfile(full_bloom_path), delete(full_bloom_path); end
