# ReadLess

ReadLess is a Flutter-based application designed to simplify and summarize PDF documents. It provides users with various summary types, including bullet points, concise summaries, detailed analyses, AI highlights, and study notes.

## Features

- **PDF Upload**: Upload PDF documents directly from your device.
- **Cloud Integration**: Uploads are handled via Cloudinary for secure and fast processing.
- **Summary Options**: Choose from multiple summary types to suit your needs.
- **Real-time Feedback**: Get instant summaries with a user-friendly interface.
- **Error Handling**: Robust error handling for file uploads and API calls.

## Project Structure

The project is organized as follows:

- **lib/**: Contains the main application code, including screens, models, services, and utilities.
- **assets/**: Stores static assets like images and JSON files.
- **android/**, **ios/**, **linux/**, **macos/**, **windows/**: Platform-specific code for Flutter.
- **test/**: Includes widget tests for ensuring application reliability.

## Dependencies

This project uses the following key dependencies:

- **Flutter**: The core framework for building the application.
- **Firebase**: For authentication, storage, and other backend services.
- **Cloudinary**: For handling PDF uploads.
- **http**: For making API calls.
- **file_picker**: For selecting files from the device.

## Getting Started

To get started with ReadLess, follow these steps:

1. Clone the repository:
   ```bash
   git clone <repository-url>
   ```
2. Navigate to the project directory:
   ```bash
   cd ReadLess
   ```
3. Install dependencies:
   ```bash
   flutter pub get
   ```
4. Run the application:
   ```bash
   flutter run
   ```

## Developer Information

Developed by Muhammad Ismaeel  
Email: m.ismaeel.developer@gmail.com
