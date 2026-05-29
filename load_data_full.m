function [lyrics, titles, authors, languages] = load_data_full(num_songs, data_file, csv_file)

    EXPECTED_VARIABLES = {'lyrics', 'titles', 'authors', 'languages'};

    h_wait = waitbar(0, 'Loading data (with language)...', 'Name', 'Load Data Full');
    cleanupObj = onCleanup(@() close_waitbar_safe(h_wait));

    if isfile(data_file)
        waitbar(0.3, h_wait, sprintf('Reading cache ''%s''...', data_file));
        fprintf('[LoadData] Loading from cache ''%s''...\n', data_file);

        data = load(data_file);

        % Check if all expected variables exist in the cache
        all_present = all(cellfun(@(v) isfield(data, v), EXPECTED_VARIABLES));

        if all_present
            lyrics    = data.lyrics;
            titles    = data.titles;
            authors   = data.authors;
            languages = data.languages;

            waitbar(1, h_wait, 'Loading complete!');
            fprintf('[LoadData] %d songs loaded from cache.\n', numel(titles));
            return;
        else
            fprintf('[LoadData] Outdated cache (missing ''languages''). Recreating...\n');
            delete(data_file);
        end
    end

    fprintf('[LoadData] Reading CSV ''%s''...\n', csv_file);
    if ~isfile(csv_file)
        error('load_data_full:missingCSV', 'CSV not found: %s', csv_file);
    end

    try
        waitbar(0.1, h_wait, 'Detecting CSV options...');
        opts = detectImportOptions(csv_file, 'TextType', 'char');

        if num_songs > 0
            opts.DataLines = [2, num_songs + 1];
        end

        waitbar(0.3, h_wait, 'Reading CSV table...');
        t = readtable(csv_file, opts);

        waitbar(0.6, h_wait, 'Identifying columns...');
        vars = lower(t.Properties.VariableNames);

        % Mandatory columns
        idx_lyrics = find(contains(vars, 'lyric') | contains(vars, 'text'), 1);
        idx_title  = find(contains(vars, 'title') | contains(vars, 'song') | contains(vars, 'track'), 1);
        idx_author = find(contains(vars, 'artist') | contains(vars, 'author'), 1);

        % Language column 
        % Preference: 'language' > 'language_ft' > 'language_cld3'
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
                'Could not identify the required columns.');
        end

        waitbar(0.8, h_wait, 'Converting columns...');

        lyrics    = clean_text_cells(table2cell(t(:, idx_lyrics)));
        titles    = clean_text_cells(table2cell(t(:, idx_title)));
        authors   = clean_text_cells(table2cell(t(:, idx_author)));

        if ~isempty(idx_lang)
            languages = clean_text_cells(table2cell(t(:, idx_lang)));
            % Normalize: lowercase, trim, replace missing with 'unknown'
            for i = 1:numel(languages)
                lg = strtrim(lower(languages{i}));
                if isempty(lg) || strcmp(lg, 'nan') || strcmp(lg, 'missing')
                    lg = 'unknown';
                end
                languages{i} = lg;
            end
        else
            warning('load_data_full:noLanguageCol', ...
                'Language column not found. Using ''unknown'' for all songs.');
            languages = repmat({'unknown'}, size(titles));
        end

    catch ME
        error('load_data_full:csvError', 'Error reading CSV:\n%s', ME.message);
    end

    if isempty(titles)
        error('load_data_full:emptyData', 'No lines read from CSV.');
    end

    waitbar(0.9, h_wait, 'Saving cache...');
    folder = fileparts(data_file);
    if ~isempty(folder) && ~exist(folder, 'dir'), mkdir(folder); end
    save(data_file, 'lyrics', 'titles', 'authors', 'languages');

    waitbar(1, h_wait, 'Done!');
    fprintf('[LoadData] %d songs extracted and saved in ''%s''.\n', numel(titles), data_file);
    pause(0.2);
end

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
