# Skin Cancer Detection using MATLAB

This project implements a complete classical machine‑learning pipeline for **skin cancer detection** using MATLAB. It includes preprocessing, lesion segmentation, feature engineering (color, texture, and shape), classification using SVM, and evaluation on validation/test datasets.

---
## 1. Project Overview
Skin cancer occurs more frequently than most other cancer types, and early detection significantly improves treatment outcomes. This project uses a combination of **image preprocessing**, **lesion segmentation**, and **hand‑crafted feature extraction** to classify skin lesions into diagnostic categories (e.g., *benign* vs *malignant*).

The full pipeline is designed to run entirely in MATLAB without external toolboxes beyond Image Processing and Statistics & ML.

---
## 2. Features Implemented
### **Preprocessing**
- Median filtering
- Illumination correction via morphological opening
- HSV‑based enhancement
- Optional grayscale conversion

### **Segmentation**
- Otsu or Adaptive thresholding
- Morphological operations (opening, closing, hole filling)
- Largest connected component isolation
- Noise and artifact removal

### **Feature Extraction**
Extracted from the segmented lesion region:
- **Color features** (RGB & HSV mean/std)
- **Texture features** using GLCM:
  - Contrast, Correlation, Energy, Homogeneity
- **Shape features**:
  - Area, Perimeter, Circularity
  - Eccentricity, Solidity, Aspect Ratio

### **Classifier**
- SVM classifier trained using ECOC framework
- RBF kernel (configurable)
- Standardization enabled

---
## 3. Folder Structure
```
SkinCancerDetection/
│
├── main.m
├── config.m
├── README.md
│
├── src/
│   ├── prepareDatastores.m
│   ├── extractDatasetFeatures.m
│   ├── preprocessSkinImage.m
│   ├── segmentLesion.m
│   ├── extractLesionFeatures.m
│   ├── trainClassifier.m
│   ├── evaluateClassifier.m
│   └── predictSingleImage.m
│
├── data/
│   ├── train/
│   │   ├── benign/
│   │   └── malignant/
│   ├── val/   *(optional)*
│   └── test/  *(optional)*
│
├── models/
└── results/
```

---
## 4. Dataset
You may use any dermoscopic skin lesion dataset. Recommended options:
- **ISIC Archive** (International Skin Imaging Collaboration)
- **HAM10000 Dataset**
- **PH2 Dermoscopy Dataset**

Dataset should be arranged as:
```
data/
  train/
    benign/
    malignant/
  val/
    benign/
    malignant/
  test/
    benign/
    malignant/
```
Folder names become class labels.

---
## 5. How to Run
Open MATLAB and run:
```matlab
main
```
The script will:
1. Load configuration
2. Prepare train/validation/test datastores
3. Extract features from all images
4. Train an SVM classifier
5. Evaluate the model
6. Save the trained model & metrics in `models/` and `results/`

---
## 6. Predicting a Single Image
Use:
```matlab
[label, score] = predictSingleImage(model, 'path/to/image.jpg', cfg);
```
You will receive:
- `label` → predicted class (categorical)
- `score` → confidence score

---
## 7. Requirements
- MATLAB R2021a or higher
- Image Processing Toolbox
- Statistics and Machine Learning Toolbox

---
## 8. License
This project is released under the MIT License.

---
## 9. Author
**Mobin Yousefi**  
GitHub: https://github.com/mobinyousefi-cs

---
## 10. Citation
If you use this project, please cite:
```
Yousefi, M. (2025). Skin Cancer Detection using MATLAB. GitHub Repository.
```

