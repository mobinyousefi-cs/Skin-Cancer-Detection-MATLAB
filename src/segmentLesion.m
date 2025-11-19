% ========================================================================
% Project: Skin Cancer Detection using MATLAB
% File: segmentLesion.m
% Author: Mobin Yousefi (GitHub: https://github.com/mobinyousefi-cs)
% Created: 2025-11-19
% Updated: 2025-11-19
% License: MIT License (see LICENSE file for details)
% ========================================================================
%
% Segment the lesion region from a preprocessed skin image.
%
% Usage:
%   mask = segmentLesion(I, cfg)
%
% I    : preprocessed RGB or grayscale image in [0, 1]
% mask : logical mask of the lesion (same height/width as I)
%

function mask = segmentLesion(I, cfg)

    if ndims(I) == 3
        % Use HSV value channel or grayscale as base for segmentation
        Ihsv = rgb2hsv(I);
        V = Ihsv(:, :, 3);
        baseImg = V;
    else
        baseImg = I;
    end

    % Normalize
    baseImg = mat2gray(baseImg);

    % Thresholding
    switch lower(cfg.segmentation.method)
        case 'adaptive'
            T = adaptthresh(baseImg, 0.5);
            mask = imbinarize(baseImg, T);
        case 'otsu'
            level = graythresh(baseImg);
            mask = imbinarize(baseImg, level);
        otherwise
            error('Unknown segmentation.method: %s', cfg.segmentation.method);
    end

    % In many dermoscopic images lesion appears darker; invert if necessary
    % Decide by comparing mean intensities inside / outside
    meanInside  = mean(baseImg(mask));
    meanOutside = mean(baseImg(~mask));
    if meanInside > meanOutside
        mask = ~mask;
    end

    % Morphological post-processing
    se = strel('disk', cfg.segmentation.structuringDisk);
    mask = imopen(mask, se);
    mask = imclose(mask, se);
    mask = imfill(mask, 'holes');

    % Remove tiny regions
    minAreaPixels = cfg.segmentation.minAreaFraction * numel(mask);
    mask = bwareaopen(mask, round(minAreaPixels));

    % Keep largest connected component (assume one main lesion)
    cc = bwconncomp(mask);
    if cc.NumObjects > 1
        numPixels = cellfun(@numel, cc.PixelIdxList);
        [~, idx] = max(numPixels);
        mask(:) = false;
        mask(cc.PixelIdxList{idx}) = true;
    end

    % Ensure logical
    mask = logical(mask);
end
