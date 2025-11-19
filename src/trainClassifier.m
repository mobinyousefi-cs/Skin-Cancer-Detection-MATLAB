% ========================================================================
% Project: Skin Cancer Detection using MATLAB
% File: trainClassifier.m
% Author: Mobin Yousefi (GitHub: https://github.com/mobinyousefi-cs)
% Created: 2025-11-19
% Updated: 2025-11-19
% License: MIT License (see LICENSE file for details)
% ========================================================================
%
% Train a binary SVM classifier for skin cancer detection.
%
% Usage:
%   svmModel = trainClassifier(XTrain, YTrain, cfg)
%

function svmModel = trainClassifier(XTrain, YTrain, cfg)

    arguments
        XTrain double
        YTrain
        cfg struct
    end

    assert(~isempty(XTrain), 'XTrain is empty.');
    assert(numel(YTrain) == size(XTrain, 1), 'XTrain/YTrain size mismatch.');

    % Ensure labels are categorical
    if ~iscategorical(YTrain)
        YTrain = categorical(YTrain);
    end

    fprintf('Training SVM classifier (%d samples, %d features)...\n', ...
        size(XTrain, 1), size(XTrain, 2));

    % Define SVM template
    t = templateSVM( ...
        'KernelFunction', cfg.svm.kernelFunction, ...
        'Standardize', cfg.svm.standardize);

    % Train with fitcecoc for extensibility (even though we have 2 classes)
    svmModel = fitcecoc(XTrain, YTrain, ...
        'Learners', t, ...
        'Coding', 'onevsall', ...
        'ClassNames', categories(YTrain));

    fprintf('Training completed.\n');
end
