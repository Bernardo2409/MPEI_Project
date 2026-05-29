% =========================================================================
% config.m — Configurações globais do projeto Song Finder
% =========================================================================

% --- Dados ---
NUM_SONGS  = 100;
DATA_FILE  = 'data/songs.mat';
CSV_FILE   = 'song_lyrics.csv';

% --- Naïve Bayes ---
NB_MODEL_FILE       = 'data/nb_model.mat';   % ficheiro cache do modelo treinado
NB_TRAIN_RATIO      = 0.80;                  % 80 % para treino, 20 % para teste
NB_LAPLACE_ALPHA    = 1;                     % suavização de Laplace (add-α)
NB_MIN_WORD_COUNT   = 3;                     % ignora palavras com menos de N ocorrências totais

% --- Bloom Filter ---
BLOOM_FILE          = 'data/bloom.mat';      % ficheiro cache do filtro
BLOOM_N             = 1000000;               % tamanho do bit-array (1 milhão de bits)
BLOOM_K             = 8;                     % número de funções de dispersão (otimizado para N=10k songs * tokens)

% --- MinHash ---
MINHASH_FILE        = 'data/minhash_sigs.mat'; % ficheiro cache das assinaturas
MINHASH_K           = 200;                    % número de funções de hash (assinatura)
MINHASH_SHINGLE_LEN = 2;                      % comprimento dos n-gramas de PALAVRAS (ex: 2 palavras)
MINHASH_THRESHOLD   = 0.005;                  % limiar para detecção de similaridade
