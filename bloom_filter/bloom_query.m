function [result, confidence] = bloom_query(bf, element)

    key = char(element);
    idx = bloom_hash(bf, key);
    result = all(bf.bits(idx));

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
