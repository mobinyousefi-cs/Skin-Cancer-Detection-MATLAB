% ========================================================================
% Project: Skin Cancer Detection using MATLAB
% File: main.m
% Author: Mobin Yousefi (GitHub: https://github.com/mobinyousefi-cs)
% Created: 2025-11-19
% Updated: 2025-11-19
% License: MIT License (see LICENSE file for details)
% ========================================================================
%
% Main entry point for the Skin Cancer Detection project.
% The pipeline is:
%   1. Load configuration
%   2. Prepare image datastores (train / validation / test)
%   3. Extract features for each dataset
%   4. Train the classifier
%   5. Evaluate on validation and test sets
%   6. Save the trained model
%
% NOTE:
%   Expected dataset structure (two classes: benign / malignant):
%     project_root/
%       data/
%         train/
%           benign/
%             *.jpg, *.png, ...
%           malignant/
%             *.jpg, *.png, ...
%         val/        (optional but recommended)
%           benign/
%           malignant/
%         test/
%           benign/
%           malignant/
%
%   Folder names under train/val/test are used as labels.
%

function main()
    fprintf('================ Skin Cancer Detection (MATLAB) ================\n');

    % Add source folder to path
    addpath(genpath(fullfile(pwd, 'src')));

    % ---------------------------------------------------------------------
    % 1. Load configuration
    % ---------------------------------------------------------------------
    cfg = config();

    if ~exist(cfg.modelDir, 'dir')
        mkdir(cfg.modelDir);
    end
    if ~exist(cfg.resultsDir, 'dir')
        mkdir(cfg.resultsDir);
    end

    rng(cfg.randomSeed);  % For reproducibility

    % ---------------------------------------------------------------------
    % 2. Prepare datastores
    % ---------------------------------------------------------------------
    fprintf('[1/5] Preparing image datastores...\n');
    [imdsTrain, imdsVal, imdsTest] = prepareDatastores(cfg);

    % ---------------------------------------------------------------------
    % 3. Extract features
    % ---------------------------------------------------------------------
    fprintf('[2/5] Extracting features for TRAIN set...\n');
    [XTrain, YTrain] = extractDatasetFeatures(imdsTrain, cfg);

    if ~isempty(imdsVal)
        fprintf('[3/5] Extracting features for VALIDATION set...\n');
        [XVal, YVal] = extractDatasetFeatures(imdsVal, cfg);
    else
        XVal = [];
        YVal = [];
    end

    if ~isempty(imdsTest)
        fprintf('[4/5] Extracting features for TEST set...\n');
        [XTest, YTest] = extractDatasetFeatures(imdsTest, cfg);
    else
        XTest = [];
        YTest = [];
    end

    % ---------------------------------------------------------------------
    % 4. Train classifier
    % ---------------------------------------------------------------------
    fprintf('[5/5] Training classifier...\n');
    svmModel = trainClassifier(XTrain, YTrain, cfg);

    % ---------------------------------------------------------------------
    % 5. Evaluate classifier
    % ---------------------------------------------------------------------
    metrics = struct();

    if ~isempty(XVal)
        fprintf('Evaluating on VALIDATION set...\n');
        metrics.val = evaluateClassifier(svmModel, XVal, YVal, 'Validation');
    end

    if ~isempty(XTest)
        fprintf('Evaluating on TEST set...\n');
        metrics.test = evaluateClassifier(svmModel, XTest, YTest, 'Test');
    end

    % ---------------------------------------------------------------------
    % 6. Save model and metrics
    % ---------------------------------------------------------------------
    modelPath = fullfile(cfg.modelDir, 'skinCancerSVM.mat');
    save(modelPath, 'svmModel', 'cfg', 'metrics', '-v7.3');
    fprintf('Model saved to: %s\n', modelPath);

    resultsPath = fullfile(cfg.resultsDir, 'metrics.mat');
    save(resultsPath, 'metrics', '-v7.3');
    fprintf('Metrics saved to: %s\n', resultsPath);

    fprintf('====================== DONE ======================\n');
end
