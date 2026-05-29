function metrics = nb_evaluate(model, lyrics_test, languages_test)
% NB_EVALUATE  Avalia o classificador Naïve Bayes no conjunto de teste.
%
% Entradas:
%   model           - struct devolvido por nb_train()
%   lyrics_test     - cell array de letras de teste
%   languages_test  - cell array de idiomas verdadeiros de teste
%
% Saída:
%   metrics - struct com:
%     .accuracy          - acurácia global
%     .precision_per_class - precisão por classe
%     .recall_per_class    - recall por classe
%     .f1_per_class        - F1 por classe
%     .macro_precision     - média de precisão (macro)
%     .macro_recall        - média de recall (macro)
%     .macro_f1            - média de F1 (macro)
%     .confusion_matrix    - matriz de confusão (C×C)
%     .classes             - classes na mesma ordem da matriz

    N_test = numel(lyrics_test);
    C = model.C;
    classes = model.classes;

    predicted = cell(1, N_test);

    h = waitbar(0, 'A avaliar o classificador NB...', 'Name', 'NB Evaluate');
    cleanup = onCleanup(@() (isgraphics(h) && close(h)));

    for i = 1:N_test
        waitbar(i / N_test, h);
        predicted{i} = nb_predict(model, lyrics_test{i});
    end

    % -----------------------------------------------------------------
    % Matriz de confusão
    % -----------------------------------------------------------------
    conf = zeros(C, C);
    for i = 1:N_test
        true_idx = find(strcmp(classes, languages_test{i}));
        pred_idx = find(strcmp(classes, predicted{i}));
        if ~isempty(true_idx) && ~isempty(pred_idx)
            conf(true_idx, pred_idx) = conf(true_idx, pred_idx) + 1;
        end
    end

    % -----------------------------------------------------------------
    % Métricas por classe
    % -----------------------------------------------------------------
    precision_per_class = zeros(C, 1);
    recall_per_class    = zeros(C, 1);
    f1_per_class        = zeros(C, 1);

    for c = 1:C
        TP = conf(c, c);
        FP = sum(conf(:, c)) - TP;
        FN = sum(conf(c, :)) - TP;

        p  = TP / max(TP + FP, 1);
        r  = TP / max(TP + FN, 1);
        f1 = 2 * p * r / max(p + r, 1e-12);

        precision_per_class(c) = p;
        recall_per_class(c)    = r;
        f1_per_class(c)        = f1;
    end

    accuracy = trace(conf) / max(sum(conf(:)), 1);

    metrics.accuracy           = accuracy;
    metrics.precision_per_class = precision_per_class;
    metrics.recall_per_class    = recall_per_class;
    metrics.f1_per_class        = f1_per_class;
    metrics.macro_precision     = mean(precision_per_class);
    metrics.macro_recall        = mean(recall_per_class);
    metrics.macro_f1            = mean(f1_per_class);
    metrics.confusion_matrix    = conf;
    metrics.classes             = classes;

    % -----------------------------------------------------------------
    % Imprimir resumo
    % -----------------------------------------------------------------
    fprintf('\n[NB] === Resultados de Avaliação ===\n');
    fprintf('  Acurácia Global : %.2f%%\n', accuracy * 100);
    fprintf('  Macro Precision : %.4f\n', metrics.macro_precision);
    fprintf('  Macro Recall    : %.4f\n', metrics.macro_recall);
    fprintf('  Macro F1        : %.4f\n', metrics.macro_f1);
    fprintf('\n  %-20s %10s %10s %10s\n', 'Idioma', 'Precision', 'Recall', 'F1');
    fprintf('  %s\n', repmat('-', 1, 55));
    for c = 1:C
        fprintf('  %-20s %10.4f %10.4f %10.4f\n', ...
            classes{c}, precision_per_class(c), recall_per_class(c), f1_per_class(c));
    end
    fprintf('\n');
end
