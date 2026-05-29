function tokens = pre_processamento(text)
% PRE_PROCESSAMENTO Normaliza e tokeniza texto.
    if isempty(text) || (~ischar(text) && ~isstring(text))
        tokens = {};
        return;
    end
    text = lower(char(text));
    
    % Remover tags de metadados entre parêntesis retos e curvos (ex: [Verse 1], (Chorus))
    text = regexprep(text, '\[.*?\]', ' ');
    text = regexprep(text, '\(.*?produced by.*?\)', ' ');
    
    % Remover acentos
    text = regexprep(text, '[áàâãä]', 'a');
    text = regexprep(text, '[éèêë]', 'e');
    text = regexprep(text, '[íìîï]', 'i');
    text = regexprep(text, '[óòôõö]', 'o');
    text = regexprep(text, '[úùûü]', 'u');
    text = regexprep(text, 'ç', 'c');
    text = regexprep(text, 'ñ', 'n');
    % Manter apenas letras e números
    text = regexprep(text, '[^a-z0-9\s]', ' ');
    % Split em palavras
    tokens = split(text);
    tokens = tokens(~cellfun(@isempty, tokens));
    tokens = tokens(:)';
end
