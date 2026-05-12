function [lyrics, titles, authors] = load_data(api_token, num_songs, data_file)
    % LOAD_DATA  Carrega letras de músicas de um ficheiro local ou da API Genius.
    %
    %   [lyrics, titles, authors] = load_data(api_token, num_songs, data_file)
    %
    %   Parâmetros:
    %     api_token      - Token de autenticação da API Genius
    %     num_songs      - Número de músicas a obter da API (se necessário)
    %     data_file      - Caminho completo para o ficheiro .mat de cache
    %
    %   Saídas:
    %     lyrics   - Cell array com as letras das músicas
    %     titles   - Cell array com os títulos
    %     authors  - Cell array com os nomes dos artistas

    EXPECTED_VARIABLES = {'lyrics', 'titles', 'authors'};

    % CORREÇÃO: Verificar se o ficheiro de DADOS existe (e usar aspas simples do MATLAB)
    if isfile(data_file)
        fprintf('Loading local data from ''%s''...\n', data_file);
        try
            data = load(data_file);
        catch ME
            error('load_data:readError', ...
                'Could not read the file ''%s'':\n%s', data_file, ME.message);
        end

        % Verificar que todas as variáveis esperadas existem no ficheiro
        for i = 1:numel(EXPECTED_VARIABLES)
            v = EXPECTED_VARIABLES{i};
            if ~isfield(data, v)
                error('load_data:missingVariable', ...
                    'The file ''%s'' does not contain the expected variable ''%s''. %s', ...
                    data_file, v, 'Delete the file and run again.');
            end
        end

        lyrics  = data.lyrics;
        titles  = data.titles;
        authors = data.authors;

        fprintf('  %d songs successfully loaded.\n', numel(titles));

    else
        fprintf('Local file not found. Loading songs from Genius API...\n');

        try
            % Nota: Certifica-te que a função load_genius_data existe no teu path
            [lyrics, titles, authors] = load_genius_data(api_token, num_songs);
        catch ME
            error('load_data:apiError', ...
                'Failed to fetch data from Genius API:\n%s\n\nCheck your token and internet connection.', ...
                ME.message);
        end

        % Validar que os dados retornados não estão vazios
        if isempty(titles)
            error('load_data:emptyData', ...
                'Genius API returned no songs. Check your token and try again.');
        end

        % Criar pasta de destino se não existir
        folder = fileparts(data_file);
        if ~isempty(folder) && ~exist(folder, 'dir')
            mkdir(folder);
        end

        % Guardar para uso futuro
        save(data_file, 'lyrics', 'titles', 'authors');
        fprintf('  %d songs saved to ''%s''.\n', numel(titles), data_file);
    end
end