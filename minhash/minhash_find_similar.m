function [top_indices, top_scores, top_titles, top_authors] = ...
    minhash_find_similar(query_text, sig_matrix, hash_params, titles, authors, q, top_n)
% MINHASH_FIND_SIMILAR  Encontra as canções mais similares a um texto de query.
%
% Entradas:
%   query_text  - string com o excerto de letra introduzido pelo utilizador
%   sig_matrix  - matriz (k × N) de assinaturas MinHash das canções do dataset
%   hash_params - parâmetros das hash functions (de minhash_build)
%   titles      - cell array com os títulos das canções (1 × N)
%   authors     - cell array com os autores das canções (1 × N)
%   q           - tamanho dos shingles de caracteres
%   top_n       - número de resultados a devolver (default: 5)
%
% Saídas:
%   top_indices - índices (1×top_n) das canções mais similares
%   top_scores  - scores de similaridade Jaccard estimados
%   top_titles  - títulos das canções encontradas
%   top_authors - artistas das canções encontradas

    if nargin < 7 || isempty(top_n), top_n = 5; end

    % -----------------------------------------------------------------
    % 1. Calcular assinatura MinHash do query
    % -----------------------------------------------------------------
    shingles_q = minhash_shingle(query_text, q);
    sig_q      = minhash_signature(shingles_q, hash_params);

    % -----------------------------------------------------------------
    % 2. Comparar com todas as assinaturas (vetorizado)
    %    sim(i) = mean(sig_q == sig_matrix(:, i))
    % -----------------------------------------------------------------
    % Expandir sig_q para comparar com toda a matriz de uma vez
    N = size(sig_matrix, 2);
    matches   = bsxfun(@eq, sig_q, sig_matrix);   % k × N lógico
    sim_scores = mean(matches, 1);                  % 1 × N

    % -----------------------------------------------------------------
    % 3. Ordenar e devolver top_n
    % -----------------------------------------------------------------
    [sorted_scores, sorted_idx] = sort(sim_scores, 'descend');

    top_n = min(top_n, N);
    top_indices = sorted_idx(1:top_n);
    top_scores  = sorted_scores(1:top_n);
    top_titles  = titles(top_indices);
    top_authors = authors(top_indices);
end
