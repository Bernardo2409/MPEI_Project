function [predicted_class, log_scores, sorted_classes, sorted_scores] = nb_predict(model, text)
% NB_PREDICT  Classifica um texto usando o modelo Naïve Bayes treinado.
%
% Entradas:
%   model  - struct devolvido por nb_train()
%   text   - string (letra bruta ou excerto) a classificar
%
% Saídas:
%   predicted_class  - string com o idioma previsto
%   log_scores       - vetor (C×1) com os log-scores de cada classe
%   sorted_classes   - cell array de classes ordenadas por score (desc)
%   sorted_scores    - scores correspondentes (normalizados como probabilidades)

    % -----------------------------------------------------------------
    % 1. Tokenizar o input
    % -----------------------------------------------------------------
    if iscell(text)
        tokens = text;          % já tokenizado
    else
        tokens = pre_processamento(char(text));
    end

    C = model.C;
    V = model.V;

    % -----------------------------------------------------------------
    % 2. Calcular log P(classe | texto) ∝ log P(classe) + Σ log P(w | classe)
    %    Apenas palavras no vocabulário contribuem
    % -----------------------------------------------------------------
    log_scores = model.log_prior(:);   % C×1, começa com log-prior

    for j = 1:numel(tokens)
        w = tokens{j};
        if isKey(model.vocab_map, w)
            v_idx = model.vocab_map(w);
            log_scores = log_scores + model.log_likelihood(:, v_idx);
        end
    end

    % -----------------------------------------------------------------
    % 3. Classe com maior log-score
    % -----------------------------------------------------------------
    [~, best_idx] = max(log_scores);
    predicted_class = model.classes{best_idx};

    % -----------------------------------------------------------------
    % 4. Converter para probabilidades (softmax nos log-scores)
    %    para apresentação amigável
    % -----------------------------------------------------------------
    shifted = log_scores - max(log_scores);   % estabilidade numérica
    probs   = exp(shifted) / sum(exp(shifted));

    [sorted_scores, sort_idx] = sort(probs, 'descend');
    sorted_classes = model.classes(sort_idx);
end
