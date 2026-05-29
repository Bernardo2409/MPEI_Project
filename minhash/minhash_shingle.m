function shingles = minhash_shingle(text, q)
% MINHASH_SHINGLE Gera n-gramas de CARACTERES (Standard para alta tolerância)
    if nargin < 2, q = 5; end
    
    % Recupera o texto normalizado (mas junta-o numa única string contínua)
    tokens = pre_processamento(text);
    if isempty(tokens)
        shingles = {};
        return;
    end
    
    clean_text = strjoin(tokens, ' ');
    L = length(clean_text);
    
    if L < q
        shingles = {clean_text};
        return;
    end
    
    n_shingles = L - q + 1;
    raw = cell(1, n_shingles);
    for i = 1:n_shingles
        raw{i} = clean_text(i : i + q - 1);
    end
    
    shingles = unique(raw);
end
