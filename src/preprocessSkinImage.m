% ========================================================================
% Project: Skin Cancer Detection using MATLAB
% File: preprocessSkinImage.m
% Author: Mobin Yousefi (GitHub: https://github.com/mobinyousefi-cs)
% Created: 2025-11-19
% Updated: 2025-11-19
% License: MIT License (see LICENSE file for details)
% ========================================================================
%
% Preprocessing routine for dermoscopic / skin lesion images.
%
% Steps:
%   - Read image (RGB or grayscale)
%   - Resize to cfg.targetSize
%   - Optional grayscale conversion
%   - Median filtering to reduce noise
%   - Basic illumination correction
%
% Usage:
%   Iout = preprocessSkinImage(Iin, cfg)
%

function Iout = preprocessSkinImage(Iin, cfg)

    % Convert to double precision in [0, 1]
    if ~isfloat(Iin)
        Iin = im2double(Iin);
    end

    % Ensure 2D or 3D format
    if ndims(Iin) == 2
        I = repmat(Iin, [1 1 3]);  % promote grayscale to RGB
    elseif ndims(Iin) == 3
        I = Iin;
    else
        error('Unsupported image dimensionality: %d', ndims(Iin));
    end

    % Resize
    I = imresize(I, cfg.targetSize);

    % Median filter (per-channel)
    r = cfg.segmentation.smoothingRadius;
    for c = 1:size(I, 3)
        I(:, :, c) = medfilt2(I(:, :, c), [r r]);
    end

    % Simple illumination correction using morphological opening (per-channel)
    se = strel('disk', cfg.segmentation.structuringDisk);
    Icorr = zeros(size(I));
    for c = 1:size(I, 3)
        background = imopen(I(:, :, c), se);
        Icorr(:, :, c) = imadjust(I(:, :, c) - background);
    end

    if cfg.useGrayscale
        Iout = rgb2gray(Icorr);
    else
        Iout = Icorr;
    end
end
