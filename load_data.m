function [lyrics, titles, authors] = load_data(num_songs, data_file, csv_file)

    EXPECTED_VARIABLES = {'lyrics', 'titles', 'authors'};

    % Barra de progresso
    h_wait = waitbar(0, 'A iniciar o carregamento...', 'Name', 'Carregamento de Dados');
    
    % Garantir que a barra fecha automaticamente no fim ou se houver um erro
    cleanupObj = onCleanup(@() close_waitbar_safe(h_wait));

    % Verificar se o ficheiro de dados (.mat) já existe
    if isfile(data_file)
        waitbar(0.4, h_wait, sprintf('A ler ficheiro de cache ''%s''...', data_file));
        fprintf('Loading local data from ''%s''...\n', data_file);
        
        try
            data = load(data_file);
        catch ME
            error('load_data:readError', ...
                'Could not read the file ''%s'':\n%s', data_file, ME.message);
        end

        waitbar(0.8, h_wait, 'A validar os dados...');
        for i = 1:numel(EXPECTED_VARIABLES)
            v = EXPECTED_VARIABLES{i};
            if ~isfield(data, v)
                error('load_data:missingVariable', ...
                    'The file ''%s'' does not contain the expected variable ''%s''. %s', ...
                    data_file, v, 'Delete the .mat file and run again.');
            end
        end

        lyrics  = data.lyrics;
        titles  = data.titles;
        authors = data.authors;

        waitbar(1, h_wait, 'Carregamento concluído!');
        fprintf('  %d songs successfully loaded from cache.\n', numel(titles));

    % Se não existir, extrair do ficheiro CSV gigante
    else
        fprintf('Local .mat file not found. Reading from huge CSV ''%s''...\n', csv_file);
        
        if ~isfile(csv_file)
            error('load_data:missingCSV', 'O ficheiro CSV não foi encontrado no caminho especificado: %s', csv_file);
        end

        try
            waitbar(0.2, h_wait, 'A ler as opções do CSV...');
            
            % Ler as opções do CSV sem ler o conteúdo todo
            opts = detectImportOptions(csv_file);
            
            % Restringir o número de linhas para não sobrecarregar a memória
            if num_songs > 0
                opts.DataLines = [2, num_songs + 1];
            end
            
            waitbar(0.4, h_wait, 'A extrair dados do CSV (isto pode demorar)...');
            
            % Ler a tabela
            t = readtable(csv_file, opts);
            
            waitbar(0.6, h_wait, 'A identificar colunas...');
            
            % Identificar colunas automaticamente
            vars = lower(t.Properties.VariableNames);
            idx_lyrics = find(contains(vars, 'lyric') | contains(vars, 'text'), 1);
            idx_title  = find(contains(vars, 'title') | contains(vars, 'song') | contains(vars, 'track'), 1);
            idx_author = find(contains(vars, 'artist') | contains(vars, 'author'), 1);
            
            if isempty(idx_lyrics) || isempty(idx_title) || isempty(idx_author)
                error('load_data:columnNotFound', ...
                      'Não foi possível adivinhar as colunas. Ajusta os índices manualmente no código.');
            end
            
            waitbar(0.8, h_wait, 'A processar e limpar o texto...');
            
            % Converter as colunas específicas
            lyrics  = table2cell(t(:, idx_lyrics));
            titles  = table2cell(t(:, idx_title));
            authors = table2cell(t(:, idx_author));
            
            % Limpar células
            lyrics  = clean_text_cells(lyrics);
            titles  = clean_text_cells(titles);
            authors = clean_text_cells(authors);
            
        catch ME
            error('load_data:csvError', ...
                'Failed to read data from CSV:\n%s', ME.message);
        end

        if isempty(titles)
            error('load_data:emptyData', 'O ficheiro CSV parece estar vazio nas linhas lidas.');
        end

        waitbar(0.9, h_wait, 'A guardar os dados na cache...');
        
        % Criar pasta de destino se não existir
        folder = fileparts(data_file);
        if ~isempty(folder) && ~exist(folder, 'dir')
            mkdir(folder);
        end

        % Guardar em .mat
        save(data_file, 'lyrics', 'titles', 'authors');
        
        waitbar(1, h_wait, 'Carregamento concluído!');
        fprintf('  %d songs extracted and saved to ''%s''.\n', numel(titles), data_file);
        
        % Pausa super rápida só para o utilizador ver a barra cheia a 100% antes de fechar
        pause(0.3); 
    end
end

% Funções

function close_waitbar_safe(h)
    % Verifica se a janela da barra de progresso ainda existe antes de a fechar
    if isgraphics(h)
        close(h);
    end
end

function out_cell = clean_text_cells(in_cell)
    % Garante que todas as células são strings/char arrays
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