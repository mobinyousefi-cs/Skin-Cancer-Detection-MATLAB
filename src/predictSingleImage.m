% ========================================================================
% Project: Skin Cancer Detection using MATLAB
% File: predictSingleImage.m
% Author: Mobin Yousefi (GitHub: https://github.com/mobinyousefi-cs)
% Created: 2025-11-19
% Updated: 2025-11-19
% License: MIT License (see LICENSE file for details)
% ========================================================================
%
% Predict lesion class for a single image using a trained model.
%
% Usage:
%   [label, score] = predictSingleImage(model, imgPath, cfg)
%

function [label, score] = predictSingleImage(model, imgPath, cfg)

    arguments
        model
        imgPath (1, :) char
        cfg struct
    end

    assert(isfile(imgPath), 'Image file not found: %s', imgPath);

    I = imread(imgPath);

    Ip   = preprocessSkinImage(I, cfg);
    mask = segmentLesion(Ip, cfg);
    feats = extractLesionFeatures(Ip, mask, cfg);

    [label, scores] = predict(model, feats);

    % For binary classification, score is the posterior probability-like
    % score for the predicted class (if available)
    if size(scores, 2) >= 2
        % Take max score
        score = max(scores, [], 2);
    else
        score = scores;
    end
end
