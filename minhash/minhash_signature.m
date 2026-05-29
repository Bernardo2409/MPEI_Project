function sig = minhash_signature(shingles, hash_params)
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
        str = char(shingles{s});
 
        h_val = uint64(5381);
        for i = 1:length(str)
          
            char_val = uint64(str(i));
            h_val = mod(h_val * 33 + char_val, p);
        end
        x = h_val;
        
        hvals = mod(a .* x + b, p);
        sig = min(sig, double(hvals));
    end
end
