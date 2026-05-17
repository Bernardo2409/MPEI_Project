function tokens = pre_processamento(text)
    % Normaliza, limpa e tokeniza o texto de uma letra de música.

    % 1. Validação de segurança do input
    if isempty(text) || (~ischar(text) && ~isstring(text))
        tokens = {};
        return;
    end

    % 2. Converter tudo para minúsculas (Case Normalization)
    text = lower(text);
    
    % 3. Substituir quebras de linha (newline e carriage returns) por espaços
    text = strrep(text, newline, ' ');
    text = strrep(text, char(13), ' ');
    
    % 4. Remover pontuação e caracteres especiais (RegEx) and outras cns
    text = regexprep(text, '[^a-záàâãéèêíóòôõúç\s]', '');
    tokens = split(text);
    tokens = tokens(~cellfun(@isempty, tokens));
    tokens = tokens(:)';
end