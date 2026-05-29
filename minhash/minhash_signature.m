function sig = minhash_signature(shingles, hash_params)
% MINHASH_SIGNATURE  Calcula a assinatura MinHash de um conjunto de shingles.
%
% Entradas:
%   shingles     - cell array de strings (conjunto de shingles)
%   hash_params  - struct com os parâmetros das k hash functions lineares:
%                  .a  - vetor k×1  (coeficientes)
%                  .b  - vetor k×1  (offsets)
%                  .p  - primo grande  (módulo)
%                  .m  - tamanho do universo de hash (2^32 - 1 tipicamente)
%
% Saída:
%   sig - vetor (k×1) com a assinatura MinHash
%         sig(i) = min_{s ∈ shingles} h_i(hash(s))
%
% Cada hash function linear:
%   h_i(x) = (a_i * x + b_i) mod p

    k   = numel(hash_params.a);
    sig = inf(k, 1);

    if isempty(shingles)
        sig = zeros(k, 1);
        return;
    end

    p = hash_params.p;
    a = hash_params.a(:);
    b = hash_params.b(:);

    for s = 1:numel(shingles)
        % Hash base da string usando Java-style hashCode (determinístico)
        x = double(string_to_int(shingles{s}));

        % k hashes: (a_i * x + b_i) mod p
        hvals = mod(a * x + b, p);   % k×1

        % MinHash: manter o mínimo
        sig = min(sig, hvals);
    end
end

% -------------------------------------------------------------------------
function h = string_to_int(str)
% Converte uma string num inteiro sem sinal de 32 bits (Java hashCode).
    h = int64(0);
    for c = str
        h = mod(int64(31) * h + int64(c), int64(2^31 - 1));
    end
    h = double(abs(h));
end
