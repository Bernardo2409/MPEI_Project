function [lyrics, titles, authors] = load_genius_data(api_token, num_songs)
    % LOAD_GENIUS_DATA Vai buscar os dados à Genius API.
    
    lyrics = cell(num_songs, 1);
    titles = cell(num_songs, 1);
    authors = cell(num_songs, 1);
    
    % Setup HTTP Headers
    options = weboptions('HeaderFields', {'Authorization', ['Bearer ' api_token]}, ...
                         'Timeout', 30);
                     
    base_url = 'https://api.genius.com';
    
    fprintf('Fetching data from Genius API...\n');
    
    songs_collected = 0;
    page = 1;
    
    search_query = 'pop'; 
    
    while songs_collected < num_songs
        % Construir o URL com paginação
        url = sprintf('%s/search?q=%s&per_page=50&page=%d', base_url, search_query, page);
        
        try
            % Fazer o pedido HTTP à API
            response = webread(url, options);
        catch ME
            warning('Erro ao contactar a API na página %d: %s', page, ME.message);
            break;
        end
        
        % A resposta JSON tem a estrutura: response -> hits -> [array de resultados]
        hits = response.response.hits;
        
        % Se não houver mais resultados, paramos o ciclo
        if isempty(hits)
            break;
        end
        
        % Percorrer os resultados da página atual
        for i = 1:numel(hits)
            if songs_collected >= num_songs
                break; % Parar nas x músicas máximas
            end
            
            % Extrair informação da música atual
            song_info = hits(i).result;
            
            songs_collected = songs_collected + 1;
            titles{songs_collected} = song_info.title;
            authors{songs_collected} = song_info.primary_artist.name;
            
            % Print do load
            fprintf('  [%d/%d] Processando: %s - %s\n', songs_collected, num_songs, authors{songs_collected}, titles{songs_collected});
            
            song_url = song_info.url;
            lyrics{songs_collected} = sprintf('Letra em falta. URL para scraping: %s', song_url);
        end
        
        page = page + 1;
    end
    
    if songs_collected < num_songs
        lyrics = lyrics(1:songs_collected);
        titles = titles(1:songs_collected);
        authors = authors(1:songs_collected);
    end
end