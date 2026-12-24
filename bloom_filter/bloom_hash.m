 function indices = bloom_hash(bf, key)

    h1 = str_hash_math(key, bf.salt1, bf.n);
    h2 = str_hash_math(key, bf.salt2, bf.n);

    if mod(h2, 2) == 0
        h2 = mod(h2 + 1, bf.n);
    end

    indices = zeros(1, bf.k);
    for i = 0 : bf.k - 1
        raw = mod(h1 + i * h2, bf.n);
        indices(i + 1) = raw + 1;
    end
end

function h = str_hash_math(str, salt, n)
    h = uint64(salt);
    for c = str
        h = mod(h * 33 + uint64(c), uint64(n));
    end
    h = double(h);
end
