% ========================================================================
% Project: Skin Cancer Detection using MATLAB
% File: extractDatasetFeatures.m
% Author: Mobin Yousefi (GitHub: https://github.com/mobinyousefi-cs)
% Created: 2025-11-19
% Updated: 2025-11-19
% License: MIT License (see LICENSE file for details)
% ========================================================================
%
% Extract feature vectors and labels from an imageDatastore.
%
% Usage:
%   [X, Y] = extractDatasetFeatures(imds, cfg)
%
%   X : N x D feature matrix
%   Y : N x 1 categorical label vector
%

function [X, Y] = extractDatasetFeatures(imds, cfg)

    if isempty(imds)
        X = [];
        Y = [];
        return;
    end

    numImages = numel(imds.Files);
    Y = imds.Labels(:);  % ensure column vector

    % ---------------------------------------------------------------------
    % Determine feature length using the first image
    % ---------------------------------------------------------------------
    I0 = readimage(imds, 1);
    I0p = preprocessSkinImage(I0, cfg);
    mask0 = segmentLesion(I0p, cfg);
    f0 = extractLesionFeatures(I0p, mask0, cfg);
    featureLength = numel(f0);

    X = zeros(numImages, featureLength, 'double');
    X(1, :) = f0(:)';

    % ---------------------------------------------------------------------
    % Process remaining images
    % ---------------------------------------------------------------------
    for i = 2:numImages
        if mod(i, 50) == 0
            fprintf('  Processed %d/%d images...\n', i, numImages);
        end
        I = readimage(imds, i);

        try
            Ip = preprocessSkinImage(I, cfg);
            mask = segmentLesion(Ip, cfg);
            feats = extractLesionFeatures(Ip, mask, cfg);

            if numel(feats) ~= featureLength
                error('Feature length mismatch (expected %d, got %d).', featureLength, numel(feats));
            end

            X(i, :) = feats(:)';
        catch ME
            warning('Feature extraction failed for image %s: %s', imds.Files{i}, ME.message);
            % Leave row as zeros; depending on your policy you could also
            % remove this sample from X and Y.
        end
    end

    fprintf('Feature extraction complete. Shape: [%d x %d]\n', size(X, 1), size(X, 2));
end
