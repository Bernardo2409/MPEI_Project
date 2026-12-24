
% Data
NUM_SONGS  = 2000;
DATA_FILE  = 'data/songs.mat';
CSV_FILE   = 'song_lyrics.csv';

% Naive Bayes
NB_MODEL_FILE       = 'data/nb_model.mat';   
NB_TRAIN_RATIO      = 0.80;                  
NB_LAPLACE_ALPHA    = 1;                     
NB_MIN_WORD_COUNT   = 3;                 

% Bloom Filter
BLOOM_FILE          = 'data/bloom.mat';
BLOOM_N             = 50000000;      
BLOOM_K             = 6;              

% MinHash
MINHASH_FILE        = 'data/minhash_sigs.mat';
MINHASH_K           = 350;                
MINHASH_SHINGLE_LEN = 3;
