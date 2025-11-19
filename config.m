% ========================================================================
% Project: Skin Cancer Detection using MATLAB
% File: config.m
% Author: Mobin Yousefi (GitHub: https://github.com/mobinyousefi-cs)
% Created: 2025-11-19
% Updated: 2025-11-19
% License: MIT License (see LICENSE file for details)
% ========================================================================
%
% Global configuration for the Skin Cancer Detection project.
%

function cfg = config()
    % Project root (assumed to be the folder where main.m lives)
    projectRoot = pwd;

    % ---------------------------- Paths ----------------------------------
    cfg.projectRoot = projectRoot;

    % Dataset directories
    cfg.dataDir   = fullfile(projectRoot, 'data');
    cfg.trainDir  = fullfile(cfg.dataDir, 'train');
    cfg.valDir    = fullfile(cfg.dataDir, 'val');   % optional
    cfg.testDir   = fullfile(cfg.dataDir, 'test');  % optional

    % Output directories
    cfg.modelDir   = fullfile(projectRoot, 'models');
    cfg.resultsDir = fullfile(projectRoot, 'results');

    % ------------------------ Data parameters ----------------------------
    % Target image size for all processing
    cfg.targetSize = [256 256];  % [height width]

    % If true, images are converted to grayscale before feature extraction
    cfg.useGrayscale = false;    % keep RGB; some features use color

    % ---------------------- Segmentation parameters ----------------------
    % These parameters control the lesion segmentation stage.
    cfg.segmentation.smoothingRadius = 3;   % median filter kernel size
    cfg.segmentation.structuringDisk  = 5;   % morphology radius

    % Thresholding method: 'adaptive' or 'otsu'
    cfg.segmentation.method = 'otsu';

    % Minimum lesion area as a fraction of the image area
    cfg.segmentation.minAreaFraction = 0.01; % 1% of image area

    % ---------------------- Feature parameters ---------------------------
    % Number of gray levels for texture features (GLCM)
    cfg.features.numGrayLevels = 32;

    % Offsets for GLCM (in pixels)
    cfg.features.glcmOffsets = [0 1; -1 1; -1 0; -1 -1];

    % ---------------------- Classifier parameters ------------------------
    % SVM options
    cfg.svm.kernelFunction = 'rbf';          % 'linear', 'rbf', 'polynomial'
    cfg.svm.standardize    = true;

    % Cross-validation folds (used internally if you extend training)
    cfg.svm.cvFolds = 5;

    % ----------------------- Reproducibility -----------------------------
    cfg.randomSeed = 42;
end
