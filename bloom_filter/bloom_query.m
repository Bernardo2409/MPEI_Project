function [result, confidence] = bloom_query(bf, element)
% BLOOM_QUERY  Verifica se um elemento pertence ao conjunto representado pelo Bloom Filter.
%
% Entradas:
%   bf      - struct Bloom Filter
%   element - string a verificar
%
% Saídas:
%   result     - true  → provavelmente pertence (possível falso positivo)
%                false → definitivamente NÃO pertence (sem falso negativo)
%   confidence - probabilidade estimada de NÃO ser falso positivo
%                (1 - taxa teórica de falsos positivos)
%
% A taxa teórica de falsos positivos é:
%   FPR ≈ (1 - e^(-k*m/n))^k
% onde m = nº elementos inseridos, n = tamanho do array, k = nº hash functions.

    key = char(element);
    idx = bloom_hash(bf, key);
    result = all(bf.bits(idx));

    % Estimativa teórica de FPR
    m = bf.count;
    n = bf.n;
    k = bf.k;
    if m > 0
        fpr_theory = (1 - exp(-k * m / n))^k;
    else
        fpr_theory = 0;
    end
    confidence = 1 - fpr_theory;
end
