function [predicted_class, log_scores, sorted_classes, sorted_scores] = nb_predict(model, text)

    if iscell(text)
        tokens = text;          % already tokenised
    else
        tokens = pre_processamento(char(text));
    end

    C = model.C;
    V = model.V;

   
    log_scores = model.log_prior(:); 

    for j = 1:numel(tokens)
        w = tokens{j};
        if isKey(model.vocab_map, w)
            v_idx = model.vocab_map(w);
            log_scores = log_scores + model.log_likelihood(:, v_idx);
        end
    end

    [~, best_idx] = max(log_scores);
    predicted_class = model.classes{best_idx};

    shifted = log_scores - max(log_scores);   % numerical stability
    probs   = exp(shifted) / sum(exp(shifted));

    [sorted_scores, sort_idx] = sort(probs, 'descend');
    sorted_classes = model.classes(sort_idx);
end
