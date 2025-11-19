% ========================================================================
% Project: Skin Cancer Detection using MATLAB
% File: evaluateClassifier.m
% Author: Mobin Yousefi (GitHub: https://github.com/mobinyousefi-cs)
% Created: 2025-11-19
% Updated: 2025-11-19
% License: MIT License (see LICENSE file for details)
% ========================================================================
%
% Evaluate a trained classifier on a dataset.
%
% Usage:
%   metrics = evaluateClassifier(model, X, Y, setName)
%
% metrics fields:
%   - accuracy
%   - confusionMatrix
%   - classNames
%   - sensitivity (per class)
%   - specificity (per class)
%

function metrics = evaluateClassifier(model, X, Y, setName)

    if nargin < 4
        setName = 'Dataset';
    end

    if isempty(X)
        warning('No samples provided to evaluateClassifier.');
        metrics = struct();
        return;
    end

    if ~iscategorical(Y)
        Y = categorical(Y);
    end

    [YPred, ~] = predict(model, X);

    % Basic accuracy
    accuracy = mean(YPred == Y);

    % Confusion matrix
    [C, classNames] = confusionmat(Y, YPred);

    % Sensitivity and specificity per class
    numClasses = numel(classNames);
    sensitivity = zeros(numClasses, 1);
    specificity = zeros(numClasses, 1);

    for i = 1:numClasses
        TP = C(i, i);
        FN = sum(C(i, :)) - TP;
        FP = sum(C(:, i)) - TP;
        TN = sum(C(:)) - TP - FN - FP;

        sensitivity(i) = TP / (TP + FN + eps);
        specificity(i) = TN / (TN + FP + eps);
    end

    metrics = struct();
    metrics.setName        = setName;
    metrics.accuracy       = accuracy;
    metrics.confusionMatrix = C;
    metrics.classNames     = classNames;
    metrics.sensitivity    = sensitivity;
    metrics.specificity    = specificity;

    % Print a compact summary
    fprintf('%s accuracy: %.2f%%%%\n', setName, accuracy * 100);
    for i = 1:numClasses
        fprintf('  Class %-12s | Sensitivity: %.2f | Specificity: %.2f\n', ...
            char(classNames(i)), sensitivity(i), specificity(i));
    end
end
