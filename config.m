% =========================================================================
% config.m — Configurações globais do projeto
% =========================================================================

% --- Dados ---
NUM_SONGS  = 2000;                   % 2000 músicas garante boa velocidade e diversidade
DATA_FILE  = 'data/songs.mat';
CSV_FILE   = 'song_lyrics.csv';

% --- Naïve Bayes ---
NB_MODEL_FILE       = 'data/nb_model.mat';   
NB_TRAIN_RATIO      = 0.80;                  
NB_LAPLACE_ALPHA    = 1;                     
NB_MIN_WORD_COUNT   = 3;                     

% --- Bloom Filter ---
BLOOM_FILE          = 'data/bloom.mat';      
BLOOM_N             = 1000000;               
BLOOM_K             = 8;                     

% --- MinHash ---
MINHASH_FILE        = 'data/minhash_sigs.mat'; 
MINHASH_K           = 150;                    % Valor ótimo (Precisão/Custo Computacional)
MINHASH_SHINGLE_LEN = 5;                      % Shingles de caracteres (q=5 ou 6) garantem 90%+ precisão
