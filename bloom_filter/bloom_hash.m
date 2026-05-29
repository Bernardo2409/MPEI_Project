function indices = bloom_hash(bf, key)
% BLOOM_HASH  Calcula os k índices de um elemento no Bloom Filter.
%
%   Método (double hashing — terceiro método dos slides):
%     h_i(x) = (h1(x) + i * h2(x))  mod  n    para i = 0, 1, ..., k-1
%
%   h1 e h2 são derivadas de Java's String hashCode com dois salts distintos.
%
% Entradas:
%   bf   - struct Bloom Filter (criado por bloom_create)
%   key  - string (char array)
%
% Saída:
%   indices - vetor de k inteiros em [1, bf.n] (indexação Matlab, 1-based)

    h1 = str_hash(key, bf.salt1, bf.n);
    h2 = str_hash(key, bf.salt2, bf.n);

    % Garantir que h2 é ímpar (para evitar ciclos em mod n quando n é potência de 2)
    if mod(h2, 2) == 0
        h2 = mod(h2 + 1, bf.n);
    end

    indices = zeros(1, bf.k);
    for i = 0 : bf.k - 1
        raw = mod(h1 + i * h2, bf.n);
        indices(i + 1) = raw + 1;    % 1-based
    end
end

% -------------------------------------------------------------------------
function h = str_hash(str, salt, n)
% Hash de uma string baseado em Java's String.hashCode, misturado com salt.
%   hash = salt
%   para cada char c:  hash = 31 * hash + double(c)
%   depois:            h = mod(abs(hash), n)

    h = salt;
    for c = str
        h = mod(int64(31) * int64(h) + int64(c), int64(2^31 - 1));
    end
    h = double(mod(abs(h), n));
end
