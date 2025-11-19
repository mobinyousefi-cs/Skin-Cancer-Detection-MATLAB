% ========================================================================
% Project: Skin Cancer Detection using MATLAB
% File: extractLesionFeatures.m
% Author: Mobin Yousefi (GitHub: https://github.com/mobinyousefi-cs)
% Created: 2025-11-19
% Updated: 2025-11-19
% License: MIT License (see LICENSE file for details)
% ========================================================================
%
% Compute a feature vector from a preprocessed lesion image and mask.
%
% Features (hand-crafted, classical):
%   - Color statistics (RGB mean/std, HSV mean/std)
%   - Texture features from GLCM (contrast, correlation, energy, homogeneity)
%   - Shape features (area, perimeter, circularity, eccentricity, solidity)
%
% Usage:
%   feats = extractLesionFeatures(I, mask, cfg)
%
% I    : preprocessed RGB or grayscale image in [0, 1]
% mask : logical lesion mask
%

function feats = extractLesionFeatures(I, mask, cfg)

    if ~islogical(mask)
        mask = logical(mask);
    end

    % Ensure mask is not empty
    if ~any(mask(:))
        warning('Empty lesion mask; returning zero feature vector.');
        feats = zeros(1, 1); %#ok<ZEROLIKE>
        return;
    end

    % ---------------------------------------------------------------------
    % 1. Color features
    % ---------------------------------------------------------------------
    if ndims(I) == 2
        Icolor = cat(3, I, I, I);
    else
        Icolor = I;
    end

    % RGB mean and std
    rgbPixels = reshape(Icolor, [], 3);
    rgbPixels = rgbPixels(mask(:), :);

    rgbMean = mean(rgbPixels, 1);
    rgbStd  = std(rgbPixels, 0, 1);

    % HSV mean and std
    Ihsv = rgb2hsv(Icolor);
    hsvPixels = reshape(Ihsv, [], 3);
    hsvPixels = hsvPixels(mask(:), :);

    hsvMean = mean(hsvPixels, 1);
    hsvStd  = std(hsvPixels, 0, 1);

    % ---------------------------------------------------------------------
    % 2. Texture features (GLCM)
    % ---------------------------------------------------------------------
    if ndims(I) == 3
        Igray = rgb2gray(I);
    else
        Igray = I;
    end

    % Normalize and quantize
    Igray = mat2gray(Igray);
    numLevels = cfg.features.numGrayLevels;
    Iquant = gray2ind(Igray, numLevels);

    offsets = cfg.features.glcmOffsets;
    glcm = graycomatrix(Iquant, 'NumLevels', numLevels, 'Offset', offsets, ...
                        'Symmetric', true);
    stats = graycoprops(glcm, {'Contrast', 'Correlation', 'Energy', 'Homogeneity'});

    % graycoprops returns a struct with fields as vectors (one per offset)
    texContrast   = mean(stats.Contrast);
    texCorrelation = mean(stats.Correlation);
    texEnergy     = mean(stats.Energy);
    texHomogeneity = mean(stats.Homogeneity);

    % ---------------------------------------------------------------------
    % 3. Shape features
    % ---------------------------------------------------------------------
    props = regionprops(mask, 'Area', 'Perimeter', 'Eccentricity', 'Solidity', 'BoundingBox');

    if numel(props) > 1
        % Should not happen if we selected the largest component, but just in case
        [~, idx] = max([props.Area]);
        props = props(idx);
    end

    area      = props.Area;
    perimeter = props.Perimeter;

    if perimeter > 0
        circularity = 4 * pi * area / (perimeter ^ 2);
    else
        circularity = 0;
    end

    eccentricity = props.Eccentricity;
    solidity     = props.Solidity;

    % Aspect ratio from bounding box
    bbox = props.BoundingBox; % [x y width height]
    aspectRatio = bbox(3) / bbox(4);

    % ---------------------------------------------------------------------
    % Concatenate all features
    % ---------------------------------------------------------------------
    feats = [ ...
        rgbMean, ...            % 3
        rgbStd, ...             % 3
        hsvMean, ...            % 3
        hsvStd, ...             % 3
        texContrast, ...        % 1
        texCorrelation, ...     % 1
        texEnergy, ...          % 1
        texHomogeneity, ...     % 1
        area, ...               % 1
        perimeter, ...          % 1
        circularity, ...        % 1
        eccentricity, ...       % 1
        solidity, ...           % 1
        aspectRatio ...         % 1
    ];

    feats = double(feats(:)');  % row vector
end
