function bf = bloom_build(titles, lyrics, n, k, bloom_file)
% BLOOM_BUILD  Constrói e popula um Bloom Filter com todos os títulos e
%              excertos de letras do dataset. Guarda em cache .mat.
%
% Entradas:
%   titles     - cell array de títulos das canções
%   lyrics     - cell array de letras das canções
%   n          - tamanho do bit-array
%   k          - número de hash functions
%   bloom_file - caminho para o ficheiro cache .mat
%
% Saída:
%   bf - Bloom Filter preenchido

    % Carregar cache se existir
    if isfile(bloom_file)
        fprintf('[Bloom] A carregar filtro de cache ''%s''...\n', bloom_file);
        data = load(bloom_file, 'bf');
        bf = data.bf;
        fprintf('[Bloom] Filtro carregado (%d elementos, n=%d, k=%d).\n', ...
            bf.count, bf.n, bf.k);
        return;
    end

    fprintf('[Bloom] A construir Bloom Filter (n=%d, k=%d)...\n', n, k);
    bf = bloom_create(n, k);

    N = numel(titles);
    h = waitbar(0, 'A indexar canções no Bloom Filter...', 'Name', 'Bloom Build');
    cleanup = onCleanup(@() (isgraphics(h) && close(h)));

    for i = 1:N
        waitbar(i / N, h);

        % Indexar título normalizado
        title_key = lower(strtrim(titles{i}));
        bf = bloom_insert(bf, title_key);

        % Indexar cada token único da letra como chave "token@songIndex"
        % (permite verificar se um dado n-grama é conhecido)
        tokens = pre_processamento(lyrics{i});
        for j = 1:numel(tokens)
            bf = bloom_insert(bf, tokens{j});
        end
    end

    % Guardar cache
    folder = fileparts(bloom_file);
    if ~isempty(folder) && ~exist(folder, 'dir'), mkdir(folder); end
    save(bloom_file, 'bf');

    fprintf('[Bloom] Filtro construído: %d elementos indexados.\n', bf.count);

    % Taxa teórica de falsos positivos
    fpr = (1 - exp(-k * bf.count / n))^k;
    fprintf('[Bloom] Taxa teórica de falsos positivos: %.4f%%\n', fpr * 100);
end
