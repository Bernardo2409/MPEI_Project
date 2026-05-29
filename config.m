% =========================================================================
% config.m — Configurações globais do projeto Song Finder
% =========================================================================

% --- Dados ---
NUM_SONGS  = 10000;
DATA_FILE  = 'data/songs.mat';
CSV_FILE   = 'song_lyrics.csv';

% --- Naïve Bayes ---
NB_MODEL_FILE       = 'data/nb_model.mat';   % ficheiro cache do modelo treinado
NB_TRAIN_RATIO      = 0.80;                  % 80 % para treino, 20 % para teste
NB_LAPLACE_ALPHA    = 1;                     % suavização de Laplace (add-α)
NB_MIN_WORD_COUNT   = 3;                     % ignora palavras com menos de N ocorrências totais

% --- Bloom Filter ---
BLOOM_FILE          = 'data/bloom.mat';      % ficheiro cache do filtro
BLOOM_N             = 200000;                % tamanho do bit-array (bits)
BLOOM_K             = 7;                     % número de funções de dispersão

% --- MinHash ---
MINHASH_FILE        = 'data/minhash_sigs.mat'; % ficheiro cache das assinaturas
MINHASH_K           = 100;                    % número de funções de hash (bandas)
MINHASH_SHINGLE_LEN = 3;                      % comprimento dos k-shingles (caracteres)
MINHASH_THRESHOLD   = 0.25;                   % limiar de similaridade de Jaccard
