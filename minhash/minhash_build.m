function [sig_matrix, hash_params] = minhash_build(lyrics, k, q, minhash_file)
% MINHASH_BUILD  Constrói a matriz de assinaturas MinHash para todas as canções.
%
% Entradas:
%   lyrics       - cell array de letras das canções (strings)
%   k            - número de hash functions (comprimento da assinatura)
%   q            - tamanho dos shingles de caracteres
%   minhash_file - caminho para o ficheiro cache .mat
%
% Saídas:
%   sig_matrix  - matriz (k × N) com as assinaturas MinHash das N canções
%   hash_params - struct com os parâmetros das hash functions gerados

    % Carregar cache se disponível
    if isfile(minhash_file)
        fprintf('[MinHash] A carregar assinaturas de cache ''%s''...\n', minhash_file);
        data = load(minhash_file, 'sig_matrix', 'hash_params');
        sig_matrix  = data.sig_matrix;
        hash_params = data.hash_params;
        fprintf('[MinHash] Assinaturas carregadas: matriz %dx%d.\n', ...
            size(sig_matrix, 1), size(sig_matrix, 2));
        return;
    end

    N = numel(lyrics);
    fprintf('[MinHash] A construir %d assinaturas (k=%d, q=%d) para %d canções...\n', k, k, q, N);

    % -----------------------------------------------------------------
    % Gerar parâmetros das k hash functions lineares: h_i(x) = (a_i*x + b_i) mod p
    % p = primo de Mersenne > 2^31
    % -----------------------------------------------------------------
    p = 2147483647;   % 2^31 - 1 (primo de Mersenne)
    rng(2025, 'twister');
    hash_params.a = randi(p - 1, k, 1);
    hash_params.b = randi(p - 1, k, 1);
    hash_params.p = p;

    % -----------------------------------------------------------------
    % Calcular assinaturas
    % -----------------------------------------------------------------
    sig_matrix = zeros(k, N);

    h = waitbar(0, 'A calcular assinaturas MinHash...', 'Name', 'MinHash Build');
    cleanup = onCleanup(@() (isgraphics(h) && close(h)));

    for i = 1:N
        if mod(i, 500) == 0
            waitbar(i / N, h, sprintf('MinHash: canção %d/%d', i, N));
        end

        shingles = minhash_shingle(lyrics{i}, q);
        sig_matrix(:, i) = minhash_signature(shingles, hash_params);
    end

    % -----------------------------------------------------------------
    % Guardar em cache
    % -----------------------------------------------------------------
    folder = fileparts(minhash_file);
    if ~isempty(folder) && ~exist(folder, 'dir'), mkdir(folder); end
    save(minhash_file, 'sig_matrix', 'hash_params', '-v7.3');

    fprintf('[MinHash] Matriz de assinaturas construída e guardada.\n');
end
