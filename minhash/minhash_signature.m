function sig = minhash_signature(shingles, hash_params)
% MINHASH_SIGNATURE Calcula a assinatura MinHash com métodos ensinados na aula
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
        
        % Hash base da string puramente em MATLAB (Algoritmo djb2 modificado)
        % Para evitar overflow no MATLAB e manter compatibilidade com operações
        % de aulas, usamos operações modulares sucessivas.
        h_val = uint64(5381);
        for i = 1:length(str)
            % h = (h * 33 + c) mod p
            % A multiplicação por 33 é feita através de bitshift e soma
            % para evitar perdas de precisão, mas em contexto de aula
            % uma simples multiplicação é mais legível.
            char_val = uint64(str(i));
            h_val = mod(h_val * 33 + char_val, p);
        end
        x = h_val;
        
        % k hashes: (a_i * x + b_i) mod p
        hvals = mod(a .* x + b, p);
        sig = min(sig, double(hvals));
    end
end
