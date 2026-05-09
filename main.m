%% Sistema de Identificação de Músicas por Letra
% Técnicas: Naive Bayes + MinHash + Bloom Filter
% API: Genius

clc; clear; close all;

%% ===================== CONFIGURAÇÃO =====================
run('config.m');
NUM_MUSICAS   = 200;   % número de músicas a carregar da API


%% ===================== 1. CARREGAR DADOS DA API =====================
FICHEIRO_DADOS = 'data/musicas.mat';

if isfile(FICHEIRO_DADOS)
    fprintf('A carregar dados locais...\n');
    load(FICHEIRO_DADOS, 'letras', 'titulos', 'autores');
    fprintf(' %d músicas carregadas do ficheiro local.\n', numel(titulos));
else
    fprintf('A carregar músicas da API Genius...\n');
    [letras, titulos, autores] = carregar_dados_genius(API_TOKEN, NUM_MUSICAS);
    
    % Guardar para não ter de carregar outra vez
    if ~exist('data', 'dir'); mkdir('data'); end
    save(FICHEIRO_DADOS, 'letras', 'titulos', 'autores');
    fprintf(' %d músicas guardadas em %s\n', numel(titulos), FICHEIRO_DADOS);
end
