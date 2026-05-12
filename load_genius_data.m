function [lyrics, titles, authors] = load_genius_data(api_token, num_songs)
    % LOAD_GENIUS_DATA Fetches song data from the Genius API.
    
    % Initialize empty cell arrays for outputs
    lyrics = cell(num_songs, 1);
    titles = cell(num_songs, 1);
    authors = cell(num_songs, 1);
    
    % Set up HTTP Headers with your Bearer Token
    options = weboptions('HeaderFields', {'Authorization', ['Bearer ' api_token]}, ...
                         'Timeout', 30);
                     
    base_url = 'https://api.genius.com';
    
    fprintf('Fetching data from Genius API...\n');
    
    % --- YOUR API LOGIC GOES HERE ---
    % Example: You will need to hit an endpoint like /search or /artists/{id}/songs
    % data = webread([base_url '/search?q=pop'], options);
    
    % Note: The Genius API provides metadata, song titles, and artist names, 
    % but it DOES NOT return the actual lyrics body in the JSON response. 
    % To get the lyrics, you usually have to extract the 'url' field from the 
    % API response and scrape the HTML from that webpage.
    
    % Dummy data just to let the script compile and proceed:
    for i = 1:num_songs
        titles{i} = sprintf('Song %d', i);
        authors{i} = 'Unknown Artist';
        lyrics{i} = 'Sample lyrics text for testing...';
    end
end