function shingles = minhash_shingle(text, q)
% MINHASH_SHINGLE Generates n-grams of words
    if nargin < 2 
        run('config.m'); 
        q = MINHASH_SHINGLE_LEN; 
    end
    
    tokens = pre_processamento(text);
    n_tokens = numel(tokens);
    
    if n_tokens < q
        if n_tokens > 0
            shingles = {strjoin(tokens, ' ')};
        else
            shingles = {};
        end
        return;
    end
    
    n_shingles = n_tokens - q + 1;
    raw = cell(1, n_shingles);
    for i = 1:n_shingles
        raw{i} = strjoin(tokens(i : i + q - 1), ' ');
    end
    shingles = unique(raw);
end
