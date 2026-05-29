function tokens = pre_processamento(text)
    % Normaliza, limpa e tokeniza o texto de uma letra de música.

    % Validação de segurança do input
    if isempty(text) || (~ischar(text) && ~isstring(text))
        tokens = {};
        return;
    end

    % Converter tudo para minúsculas (Case Normalization)
    text = lower(text);
    
    % Remover acentos (Normalization)
    text = regexprep(text, '[áàâãä]', 'a');
    text = regexprep(text, '[éèêë]', 'e');
    text = regexprep(text, '[íìîï]', 'i');
    text = regexprep(text, '[óòôõö]', 'o');
    text = regexprep(text, '[úùûü]', 'u');
    text = regexprep(text, 'ç', 'c');
    text = regexprep(text, 'ñ', 'n');
    
    % Substituir quebras de linha (newline e carriage returns) por espaços
    text = strrep(text, newline, ' ');
    text = strrep(text, char(13), ' ');
    
    % Remover pontuação e caracteres especiais (RegEx) - manter letras e números
    text = regexprep(text, '[^a-z0-9\s]', '');
    tokens = split(text);
    tokens = tokens(~cellfun(@isempty, tokens));
    tokens = tokens(:)';
end
