function shingles = minhash_shingle(text, q)
% MINHASH_SHINGLE  Gera o conjunto de q-shingles de caracteres de um texto.
%
% Entradas:
%   text - string (letra da canção ou título)
%   q    - tamanho do shingle em caracteres (tipicamente 2–5)
%
% Saída:
%   shingles - cell array de strings únicas (conjunto de q-shingles)

    if nargin < 2, q = 3; end

    text = lower(char(text));
    % Remover caracteres que não sejam letras/dígitos/espaço
    text = regexprep(text, '[^a-z0-9\s]', '');
    % Colapsar espaços múltiplos
    text = regexprep(text, '\s+', ' ');
    text = strtrim(text);

    L = length(text);
    if L < q
        shingles = {text};
        return;
    end

    n_shingles = L - q + 1;
    raw = cell(1, n_shingles);
    for i = 1:n_shingles
        raw{i} = text(i : i + q - 1);
    end

    shingles = unique(raw);   % conjunto → sem duplicados
end
