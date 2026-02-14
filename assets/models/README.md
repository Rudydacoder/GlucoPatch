# TensorFlow Lite Model Setup

## Download MobileNet Model

The app uses MobileNet v1 for food image recognition. You need to download the model file and place it in the correct directory.

### Option 1: Download Pre-trained MobileNet (Recommended)

1. Download the MobileNet v1 model from TensorFlow:
   ```
   https://storage.googleapis.com/download.tensorflow.org/models/mobilenet_v1_2018_08_02/mobilenet_v1_1.0_224.tgz
   ```

2. Extract the `.tgz` file

3. Copy `mobilenet_v1_1.0_224.tflite` to:
   ```
   assets/models/mobilenet_v1_1.0_224.tflite
   ```

### Option 2: Use Google's Teachable Machine (Custom Food Model)

If you want a model specifically trained on food images:

1. Go to [Teachable Machine](https://teachablemachine.withgoogle.com/)
2. Create a new "Image Project"
3. Add classes for common foods (biryani, pizza, rice, etc.)
4. Upload training images for each food type
5. Train the model
6. Export as "TensorFlow Lite" → "Floating point"
7. Download and rename to `mobilenet_v1_1.0_224.tflite`
8. Place in `assets/models/` directory

### Fallback Behavior

If the model file is not found, the app will gracefully fall back to search-only mode. Users can still manually search and select foods from the database.

## Directory Structure

```
assets/
├── models/
│   └── mobilenet_v1_1.0_224.tflite  (you need to add this)
└── labels.txt  (already included)
```

## Testing

After adding the model:
1. Run `flutter pub get`
2. Restart the app
3. Navigate to Meal Entry
4. Take a photo of food
5. The AI should detect and suggest food items

## Note for Windows

The `tflite_flutter` package supports Windows. On first run, it will automatically download the required TensorFlow Lite runtime libraries.
