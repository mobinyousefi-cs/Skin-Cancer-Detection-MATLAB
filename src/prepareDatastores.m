% ========================================================================
% Project: Skin Cancer Detection using MATLAB
% File: prepareDatastores.m
% Author: Mobin Yousefi (GitHub: https://github.com/mobinyousefi-cs)
% Created: 2025-11-19
% Updated: 2025-11-19
% License: MIT License (see LICENSE file for details)
% ========================================================================
%
% Build imageDatastore objects for train / validation / test splits.
%
% Usage:
%   [imdsTrain, imdsVal, imdsTest] = prepareDatastores(cfg)
%
function [imdsTrain, imdsVal, imdsTest] = prepareDatastores(cfg)

    % --------------------------- Train -----------------------------------
    assert(isfolder(cfg.trainDir), 'Train directory does not exist: %s', cfg.trainDir);
    imdsTrain = imageDatastore(cfg.trainDir, ...
        'IncludeSubfolders', true, ...
        'FileExtensions', {'.jpg', '.jpeg', '.png', '.bmp', '.tif', '.tiff'}, ...
        'LabelSource', 'foldernames');

    % -------------------------- Validation -------------------------------
    if isfolder(cfg.valDir)
        imdsVal = imageDatastore(cfg.valDir, ...
            'IncludeSubfolders', true, ...
            'FileExtensions', {'.jpg', '.jpeg', '.png', '.bmp', '.tif', '.tiff'}, ...
            'LabelSource', 'foldernames');
    else
        warning('Validation directory not found: %s. Validation set will be empty.', cfg.valDir);
        imdsVal = [];
    end

    % ----------------------------- Test ----------------------------------
    if isfolder(cfg.testDir)
        imdsTest = imageDatastore(cfg.testDir, ...
            'IncludeSubfolders', true, ...
            'FileExtensions', {'.jpg', '.jpeg', '.png', '.bmp', '.tif', '.tiff'}, ...
            'LabelSource', 'foldernames');
    else
        warning('Test directory not found: %s. Test set will be empty.', cfg.testDir);
        imdsTest = [];
    end

    % Display dataset statistics
    fprintf('Train images: %d\n', numel(imdsTrain.Files));
    if ~isempty(imdsVal)
        fprintf('Validation images: %d\n', numel(imdsVal.Files));
    else
        fprintf('Validation images: 0 (not provided)\n');
    end
    if ~isempty(imdsTest)
        fprintf('Test images: %d\n', numel(imdsTest.Files));
    else
        fprintf('Test images: 0 (not provided)\n');
    end

    if ~isempty(imdsTrain)
        disp('Training label distribution:');
        disp(countEachLabel(imdsTrain));
    end
end
