function sim = minhash_jaccard(sig_a, sig_b)
% MINHASH_JACCARD  Estima a similaridade de Jaccard entre dois conjuntos
%                  a partir das suas assinaturas MinHash.
%
% Entradas:
%   sig_a, sig_b - vetores k×1 de assinaturas MinHash
%
% Saída:
%   sim - estimativa da similaridade de Jaccard em [0, 1]
%         (fração de posições onde sig_a == sig_b)

    sim = mean(sig_a == sig_b);
end
