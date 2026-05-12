%% Sistema de Identificação de Músicas por Letra
% Técnicas : Naive Bayes + MinHash + Bloom Filter
% API      : Genius

clc; clear; close all;

%% CONFIGURAÇÃO
script_dir = fileparts(mfilename('fullpath'));

% Carregar variáveis de ambiente do ficheiro .env
load_env(fullfile(script_dir, '.env'));

% Carregar configurações do projeto
run(fullfile(script_dir, 'config.m'));

% Garantir que o token existe 
if ~exist('GENIUS_API_TOKEN', 'var')
    error('GENIUS_API_TOKEN not found. Verify the .env file.');
end

%% CARREGAR DADOS
fprintf('\n=== LOADING DATA ===\n');

% Ajustado o caminho do ficheiro de dados para ser relativo ao script_dir
full_data_path = fullfile(script_dir, DATA_FILE);

% Alterado de API_TOKEN para GENIUS_API_TOKEN (conforme definido no .env)
[lyrics, titles, authors] = load_data(GENIUS_API_TOKEN, NUM_SONGS, full_data_path);

% Validação pós-carregamento
assert(~isempty(lyrics),  '0 songs loaded.');
assert(numel(lyrics) == numel(titles) && numel(titles) == numel(authors), ...
    'Inconsistent data: lyrics, titles, and authors have different lengths.');

fprintf('\nData ready: %d songs from %d different artists.\n', ...
    numel(titles), numel(unique(authors)));

%% 3. (PRÓXIMO PASSO) PRÉ-PROCESSAMENTO
% TODO: normalizar letras (minúsculas, remover pontuação, tokenizar)

%% 4. (PRÓXIMO PASSO) TREINO DO MODELO
% TODO: treinar classificador Naive Bayes

%% 5. (PRÓXIMO PASSO) INDEXAÇÃO
% TODO: construir MinHash LSH e Bloom Filter

%% 6. (PRÓXIMO PASSO) IDENTIFICAÇÃO
% TODO: interface de pesquisa por fragmento de letra