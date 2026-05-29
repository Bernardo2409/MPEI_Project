function [lyrics, titles, authors, languages] = load_data_full(num_songs, data_file, csv_file)
% LOAD_DATA_FULL  Extensão de load_data que também carrega a coluna de idioma
%                 presente no dataset Genius Song Lyrics.
%
% O dataset Kaggle "Genius Song Lyrics with Language Information" contém
% colunas: title, tag, artist, year, views, features, lyrics, id, language_cld3,
%          language_ft, language
%
% Esta função tenta carregar do cache .mat (com a variável 'languages').
% Se o cache não tiver 'languages', apaga e recria.
%
% Entradas / Saídas: idênticas a load_data(), mais:
%   languages - cell array (1×N) com o idioma de cada canção

    EXPECTED_VARIABLES = {'lyrics', 'titles', 'authors', 'languages'};

    h_wait = waitbar(0, 'A carregar dados (com idioma)...', 'Name', 'Load Data Full');
    cleanupObj = onCleanup(@() close_waitbar_safe(h_wait));

    % ------------------------------------------------------------------
    % Tentar carregar do cache
    % ------------------------------------------------------------------
    if isfile(data_file)
        waitbar(0.3, h_wait, sprintf('A ler cache ''%s''...', data_file));
        fprintf('[LoadData] A carregar de cache ''%s''...\n', data_file);

        data = load(data_file);

        % Verificar se todas as variáveis esperadas existem no cache
        all_present = all(cellfun(@(v) isfield(data, v), EXPECTED_VARIABLES));

        if all_present
            lyrics    = data.lyrics;
            titles    = data.titles;
            authors   = data.authors;
            languages = data.languages;

            waitbar(1, h_wait, 'Carregamento concluído!');
            fprintf('[LoadData] %d canções carregadas do cache.\n', numel(titles));
            return;
        else
            fprintf('[LoadData] Cache desatualizado (sem ''languages''). A recriar...\n');
            delete(data_file);
        end
    end

    % ------------------------------------------------------------------
    % Ler do CSV
    % ------------------------------------------------------------------
    fprintf('[LoadData] A ler CSV ''%s''...\n', csv_file);
    if ~isfile(csv_file)
        error('load_data_full:missingCSV', 'CSV não encontrado: %s', csv_file);
    end

    try
        waitbar(0.1, h_wait, 'A detetar opções do CSV...');
        opts = detectImportOptions(csv_file, 'TextType', 'char');

        if num_songs > 0
            opts.DataLines = [2, num_songs + 1];
        end

        waitbar(0.3, h_wait, 'A ler tabela CSV...');
        t = readtable(csv_file, opts);

        waitbar(0.6, h_wait, 'A identificar colunas...');
        vars = lower(t.Properties.VariableNames);

        % Colunas obrigatórias
        idx_lyrics = find(contains(vars, 'lyric') | contains(vars, 'text'), 1);
        idx_title  = find(contains(vars, 'title') | contains(vars, 'song') | contains(vars, 'track'), 1);
        idx_author = find(contains(vars, 'artist') | contains(vars, 'author'), 1);

        % Coluna de idioma (específica do dataset Genius)
        % Preferência: 'language' > 'language_ft' > 'language_cld3'
        idx_lang = find(strcmp(vars, 'language'), 1);
        if isempty(idx_lang)
            idx_lang = find(contains(vars, 'language_ft'), 1);
        end
        if isempty(idx_lang)
            idx_lang = find(contains(vars, 'language_cld3'), 1);
        end
        if isempty(idx_lang)
            idx_lang = find(contains(vars, 'language'), 1);
        end

        if isempty(idx_lyrics) || isempty(idx_title) || isempty(idx_author)
            error('load_data_full:columnNotFound', ...
                'Não foi possível identificar as colunas obrigatórias.');
        end

        waitbar(0.8, h_wait, 'A converter colunas...');

        lyrics    = clean_text_cells(table2cell(t(:, idx_lyrics)));
        titles    = clean_text_cells(table2cell(t(:, idx_title)));
        authors   = clean_text_cells(table2cell(t(:, idx_author)));

        if ~isempty(idx_lang)
            languages = clean_text_cells(table2cell(t(:, idx_lang)));
            % Normalizar: minúsculas, trim, substituir ausentes por 'unknown'
            for i = 1:numel(languages)
                lg = strtrim(lower(languages{i}));
                if isempty(lg) || strcmp(lg, 'nan') || strcmp(lg, 'missing')
                    lg = 'unknown';
                end
                languages{i} = lg;
            end
        else
            warning('load_data_full:noLanguageCol', ...
                'Coluna de idioma não encontrada. A usar ''unknown'' para todas as canções.');
            languages = repmat({'unknown'}, size(titles));
        end

    catch ME
        error('load_data_full:csvError', 'Erro ao ler CSV:\n%s', ME.message);
    end

    if isempty(titles)
        error('load_data_full:emptyData', 'Nenhuma linha lida do CSV.');
    end

    waitbar(0.9, h_wait, 'A guardar cache...');
    folder = fileparts(data_file);
    if ~isempty(folder) && ~exist(folder, 'dir'), mkdir(folder); end
    save(data_file, 'lyrics', 'titles', 'authors', 'languages');

    waitbar(1, h_wait, 'Concluído!');
    fprintf('[LoadData] %d canções extraídas e guardadas em ''%s''.\n', numel(titles), data_file);
    pause(0.2);
end

% -------------------------------------------------------------------------
function close_waitbar_safe(h)
    if isgraphics(h), close(h); end
end

function out_cell = clean_text_cells(in_cell)
    out_cell = cell(size(in_cell));
    for i = 1:numel(in_cell)
        val = in_cell{i};
        if ismissing(val)
            out_cell{i} = '';
        elseif isstring(val)
            out_cell{i} = char(val);
        elseif isnumeric(val)
            out_cell{i} = num2str(val);
        else
            out_cell{i} = val;
        end
    end
end
