function bf = bloom_insert(bf, elements)

    % Accept simple string or cell array
    if ischar(elements) || isstring(elements)
        elements = { char(elements) };
    end

    for i = 1:numel(elements)
        key = char(elements{i});
        if isempty(key), continue; end

        idx = bloom_hash(bf, key);
        bf.bits(idx) = true;
        bf.count = bf.count + 1;
    end
end
