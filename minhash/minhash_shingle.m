function shingles = minhash_shingle(text, q)
% MINHASH_SHINGLE  Gera o conjunto de q-shingles de PALAVRAS de um texto.
%
% Entradas:
%   text - string (letra da canção ou título)
%   q    - número de palavras por shingle (tipicamente 2–3)
%
% Saída:
%   shingles - cell array de strings únicas (conjunto de n-gramas de palavras)

    if nargin < 2, q = 2; end

    % Normalização básica
    text = lower(char(text));
    
    % Remover acentos (Normalization)
    text = regexprep(text, '[áàâãä]', 'a');
    text = regexprep(text, '[éèêë]', 'e');
    text = regexprep(text, '[íìîï]', 'i');
    text = regexprep(text, '[óòôõö]', 'o');
    text = regexprep(text, '[úùûü]', 'u');
    text = regexprep(text, 'ç', 'c');
    text = regexprep(text, 'ñ', 'n');

    % Remover caracteres especiais, mantendo apenas letras, números e espaços
    text = regexprep(text, '[^a-z0-9\s]', ' ');
    
    % Tokenização por palavras
    tokens = split(text);
    tokens = tokens(~cellfun(@isempty, tokens)); % Remover tokens vazios
    
    num_tokens = numel(tokens);
    if num_tokens < q
        % Se o texto for menor que q palavras, o shingle é o texto todo
        if num_tokens == 0
            shingles = {};
        else
            shingles = {strjoin(tokens, ' ')};
        end
        return;
    end

    % Gerar n-gramas de palavras
    n_shingles = num_tokens - q + 1;
    raw = cell(1, n_shingles);
    for i = 1:n_shingles
        raw{i} = strjoin(tokens(i : i + q - 1), ' ');
    end

    shingles = unique(raw);   % conjunto → sem duplicados
end
