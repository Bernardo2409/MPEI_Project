function sim = minhash_jaccard(sig_a, sig_b)

    sim = mean(sig_a == sig_b);
end
