function tokens = pre_processamento(text)
    % Normaliza, limpa e tokeniza o texto de uma letra de música.

    % Validação de segurança do input
    if isempty(text) || (~ischar(text) && ~isstring(text))
        tokens = {};
        return;
    end

    % Converter tudo para minúsculas (Case Normalization)
    text = lower(text);
    
    % Substituir quebras de linha (newline e carriage returns) por espaços
    text = strrep(text, newline, ' ');
    text = strrep(text, char(13), ' ');
    
    % Remover pontuação e caracteres especiais (RegEx)
    text = regexprep(text, '[^a-záàâãéèêíóòôõúç\s]', '');
    tokens = split(text);
    tokens = tokens(~cellfun(@isempty, tokens));
    tokens = tokens(:)';
end
