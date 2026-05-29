function bf = bloom_create(n, k)
% BLOOM_CREATE  Inicializa a estrutura de dados de um Bloom Filter.
%
% Entradas:
%   n  - tamanho do bit-array (número de bits)
%   k  - número de funções de dispersão
%
% Saída:
%   bf - struct com os campos:
%     .bits    - vetor lógico de n bits (todos a false inicialmente)
%     .n       - tamanho do array
%     .k       - número de hash functions
%     .count   - número de elementos inseridos
%     .salts   - vetor de k salts aleatórios para as k hash functions
%
% Método de criação das k hash functions (terceiro método dos slides):
%   h_i(x) = (h1(x) + i * h2(x))  mod  n
% onde h1 e h2 são duas funções base independentes.
% Os 'salts' são usados para derivar h1 e h2 deterministicamente.

    arguments
        n (1,1) double {mustBeInteger, mustBePositive}
        k (1,1) double {mustBeInteger, mustBePositive}
    end

    bf.bits  = false(1, n);
    bf.n     = n;
    bf.k     = k;
    bf.count = 0;

    % Dois salts fixos para h1 e h2 (reprodutíveis entre sessões)
    % Usamos números primos grandes como sementes
    rng(42, 'twister');
    bf.salt1 = randi(2^31 - 1);
    bf.salt2 = randi(2^31 - 1);
end
