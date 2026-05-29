function bf = bloom_insert(bf, elements)
% BLOOM_INSERT  Insere um ou mais elementos no Bloom Filter.
%
% Entradas:
%   bf       - struct Bloom Filter (criado por bloom_create)
%   elements - string única OU cell array de strings
%
% Saída:
%   bf - Bloom Filter atualizado

    % Aceitar string simples ou cell array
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
