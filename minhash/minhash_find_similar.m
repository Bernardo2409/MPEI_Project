function [top_indices, top_scores, top_titles, top_authors] = minhash_find_similar(query_text, sig_matrix, hash_params, titles, authors, q, top_n)
% MINHASH_FIND_SIMILAR Procura a assinatura mais próxima
    if nargin < 7 || isempty(top_n), top_n = 3; end

    shingles_q = minhash_shingle(query_text, q);
    sig_q      = minhash_signature(shingles_q, hash_params);

    N = size(sig_matrix, 2);
    matches   = bsxfun(@eq, sig_q, sig_matrix);
    sim_scores = mean(matches, 1);

    [sorted_scores, sorted_idx] = sort(sim_scores, 'descend');

    top_n = min(top_n, N);
    top_indices = sorted_idx(1:top_n);
    top_scores  = sorted_scores(1:top_n);
    top_titles  = titles(top_indices);
    top_authors = authors(top_indices);
end
