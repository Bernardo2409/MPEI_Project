function sig = minhash_signature(shingles, hash_params)
% MINHASH_SIGNATURE  Calcula a assinatura MinHash de um conjunto de shingles.
%
% Entradas:
%   shingles     - cell array de strings (conjunto de shingles)
%   hash_params  - struct com os parâmetros das k hash functions lineares:
%                  .a  - vetor k×1  (coeficientes)
%                  .b  - vetor k×1  (offsets)
%                  .p  - primo grande  (módulo)
%
% Saída:
%   sig - vetor (k×1) com a assinatura MinHash

    k = numel(hash_params.a);
    sig = inf(k, 1);

    if isempty(shingles)
        sig = zeros(k, 1);
        return;
    end

    p = uint64(hash_params.p);
    a = uint64(hash_params.a(:));
    b = uint64(hash_params.b(:));

    for s = 1:numel(shingles)
        % Hash base da string usando DJB2
        str = char(shingles{s});
        hash_val = uint32(5381);
        for i = 1:length(str)
            hash_val = bitadd(bitshift(hash_val, 5), hash_val) + uint32(str(i));
        end
        x = uint64(hash_val);

        % k hashes: (a_i * x + b_i) mod p usando uint64 para precisão total
        % hvals será (k x 1)
        hvals = mod(a .* x + b, p);

        % MinHash: manter o mínimo (convertendo de volta para double para a matriz)
        sig = min(sig, double(hvals));
    end
end

function res = bitadd(a, b)
    res = uint32(double(a) + double(b));
end
