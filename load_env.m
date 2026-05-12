function load_env(env_path)
    % CARREGAR_ENV Lê um ficheiro .env e carrega as variáveis para o workspace base.
    
    if ~isfile(env_path)
        error('.env file not found at: %s', env_path);
    end
    
    fid = fopen(env_path, 'r');
    if fid == -1
        error('Could not open the .env file');
    end
    
    cleanUp = onCleanup(@() fclose(fid));
    
    while ~feof(fid)
        line = strtrim(fgetl(fid));
        
        % Ignorar linhas vazias ou comentários
        if isempty(line) || startsWith(line, '#') || startsWith(line, '%')
            continue;
        end
        
        % Dividir a linha no primeiro sinal de '='
        parts = split(line, '=');
        if numel(parts) >= 2
            key = strtrim(parts{1});
            % Juntar o resto caso o valor também contenha '='
            value = strtrim(strjoin(parts(2:end), '='));
            
            % Atribuir a variável ao workspace 'base' (onde os scripts correm)
            assignin('base', key, value);
        end
    end
end