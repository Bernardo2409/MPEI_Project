clc; clear; close all;

%% CONFIGURAÇÃO
script_dir = fileparts(mfilename('fullpath'));

run(fullfile(script_dir, 'config.m'));

%% CARREGAR DADOS
fprintf('\n LOADING DATA \n');

full_data_path = fullfile(script_dir, DATA_FILE);
full_csv_path  = fullfile(script_dir, CSV_FILE);

[lyrics, titles, authors] = load_data(NUM_SONGS, full_data_path, full_csv_path);

% Validação pós-carregamento
assert(~isempty(lyrics),  '0 songs loaded.');
assert(numel(lyrics) == numel(titles) && numel(titles) == numel(authors), ...
    'Inconsistent data: lyrics, titles, and authors have different lengths.');

fprintf('\nData ready: %d songs from %d different artists.\n', ...
    numel(titles), numel(unique(authors)));

%% 3.PRÉ-PROCESSAMENTO
fprintf('\n PRE-PROCESSING DATA \n');
h_wait_prep = waitbar(0, 'A normalizar e tokenizar as letras...', 'Name', 'Pré-processamento');

% Criar um cell array para guardar as letras já tratadas (tokens)
processed_lyrics = cell(size(lyrics));
num_loaded = numel(lyrics);

for i = 1:num_loaded
    % Atualiza a barra de progresso
    waitbar(i/num_loaded, h_wait_prep);
    
    % Aplicar a tua função a cada letra individual
    processed_lyrics{i} = pre_processamento(lyrics{i});
end

close(h_wait_prep);
fprintf('Pré-processamento concluído para %d músicas.\n', num_loaded);