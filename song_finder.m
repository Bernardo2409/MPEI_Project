function song_finder(nb_model, bloom_filter, sig_matrix, hash_params, ...
                     titles, authors, languages, q, top_n)
% SONG_FINDER  Interface interativa que, dado um excerto de letra introduzido
%              pelo utilizador, aplica os três algoritmos:
%
%  1. Bloom Filter  — verifica rapidamente se algum token do excerto é
%                     reconhecido no dataset (pré-filtro).
%  2. Naïve Bayes   — classifica o idioma provável do excerto.
%  3. MinHash       — encontra as canções com letras mais parecidas.
%
% Entradas:
%   nb_model     - modelo Naïve Bayes (struct de nb_train)
%   bloom_filter - struct Bloom Filter (de bloom_build)
%   sig_matrix   - matriz de assinaturas MinHash (k × N)
%   hash_params  - parâmetros das hash functions (de minhash_build)
%   titles       - cell array de títulos (1 × N)
%   authors      - cell array de artistas (1 × N)
%   languages    - cell array de idiomas (1 × N)  [usado para estatísticas]
%   q            - tamanho dos shingles de caracteres
%   top_n        - número de resultados a apresentar (default: 5)

    if nargin < 9 || isempty(top_n), top_n = 5; end

    fprintf('\n');
    fprintf('╔══════════════════════════════════════════════════════╗\n');
    fprintf('║              🎵  SONG FINDER  🎵                     ║\n');
    fprintf('║  Escreve um excerto de letra para encontrar a canção  ║\n');
    fprintf('║  (escreve ''sair'' para terminar)                      ║\n');
    fprintf('╚══════════════════════════════════════════════════════╝\n\n');

    while true
        query = input('► Excerto: ', 's');
        query = strtrim(query);

        if isempty(query), continue; end
        if strcmpi(query, 'sair') || strcmpi(query, 'quit') || strcmpi(query, 'exit')
            fprintf('Até logo! 🎵\n');
            break;
        end

        fprintf('\n');

        % ==============================================================
        % PASSO 1 — BLOOM FILTER: verificar se o excerto é "conhecido"
        % ==============================================================
        fprintf('─── [1/3] Bloom Filter ───────────────────────────────\n');
        tokens_q = pre_processamento(query);
        known_tokens   = {};
        unknown_tokens = {};

        for i = 1:numel(tokens_q)
            [found, ~] = bloom_query(bloom_filter, tokens_q{i});
            if found
                known_tokens{end+1} = tokens_q{i}; %#ok<AGROW>
            else
                unknown_tokens{end+1} = tokens_q{i}; %#ok<AGROW>
            end
        end

        pct_known = 100 * numel(known_tokens) / max(numel(tokens_q), 1);
        fprintf('  Tokens reconhecidos: %d/%d (%.0f%%)\n', ...
            numel(known_tokens), numel(tokens_q), pct_known);

        if pct_known < 10
            fprintf('  ⚠ Muito poucos tokens conhecidos. ');
            fprintf('O excerto pode não estar no dataset.\n');
        elseif pct_known < 40
            fprintf('  ℹ Alguns tokens reconhecidos. Resultados podem ser limitados.\n');
        else
            fprintf('  ✓ Excerto provavelmente tem correspondência no dataset.\n');
        end

        % ==============================================================
        % PASSO 2 — NAÏVE BAYES: classificar idioma
        % ==============================================================
        fprintf('\n─── [2/3] Naïve Bayes – Classificação de Idioma ─────\n');

        [pred_lang, ~, sorted_classes, sorted_probs] = nb_predict(nb_model, query);

        fprintf('  Idioma previsto : %s (confiança: %.1f%%)\n', ...
            pred_lang, sorted_probs(1) * 100);

        % Mostrar top-3 idiomas
        n_show = min(3, numel(sorted_classes));
        fprintf('  Top %d idiomas:\n', n_show);
        for c = 1:n_show
            bar_len = round(sorted_probs(c) * 30);
            bar_str = [repmat('█', 1, bar_len), repmat('░', 1, 30 - bar_len)];
            fprintf('    %-12s %s %.1f%%\n', ...
                sorted_classes{c}, bar_str, sorted_probs(c) * 100);
        end

        % ==============================================================
        % PASSO 3 — MINHASH: encontrar canções similares
        % ==============================================================
        fprintf('\n─── [3/3] MinHash – Canções com Letras Similares ────\n');

        [top_idx, top_scores, top_titles, top_auth] = ...
            minhash_find_similar(query, sig_matrix, hash_params, ...
                                 titles, authors, q, top_n);

        % Filtrar apenas resultados com alguma similaridade real
        valid_mask = top_scores > 0;
        top_idx = top_idx(valid_mask);
        top_scores = top_scores(valid_mask);
        top_titles = top_titles(valid_mask);
        top_auth = top_auth(valid_mask);

        if isempty(top_idx)
            fprintf('  ❌ Nenhuma letra similar encontrada no dataset atual.\n');
            fprintf('     (Dica: Verifique se a música está no lote de %d músicas carregadas)\n', numel(titles));
        else
            fprintf('  Top %d resultados encontrados:\n', numel(top_idx));
            fprintf('  %3s  %-35s %s\n', 'Nº', 'Título', 'Jaccard');
            fprintf('  %s\n', repmat('-', 1, 50));
            for r = 1:numel(top_idx)
                t_str = truncate_str(top_titles{r}, 33);
                fprintf('  %3d  %-35s %.4f\n', ...
                    r, t_str, top_scores(r));
            end

            % Destaque extra: melhor resultado
            fprintf('\n  🎵 Melhor correspondência: "%s" (Similaridade: %.2f%%)\n', ...
                top_titles{1}, top_scores(1) * 100);
        end

        fprintf('\n%s\n\n', repmat('─', 1, 56));
    end
end

% -------------------------------------------------------------------------
function s = truncate_str(s, maxlen)
    if length(s) > maxlen
        s = [s(1:maxlen-1), '…'];
    end
end
