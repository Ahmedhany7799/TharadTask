# Tharad_task

Project Name: Flutter Authentication & Profile Management App

The Tharad Task App allows users to seamlessly sign up, log in, and manage their profiles. With a clean and modern UI, this app provides a great user experience, whether you're logging in for the first time or updating your profile details. The app features authentication, profile management, and data caching to ensure users can access their profiles even offline.


![Tharad Task Demo] :---(https://github.com/user-attachments/assets/4097870d-0677-49b7-9408-1c42a3b6760f)



✨ Highlights
“Streamlined login. Effortless profile management.”

🧑‍🤝‍🧑 Authentication Flow – Email and password login with secure authentication.

🖼️ Profile Management – Update user details, including uploading profile pictures.

📦 Offline Support – Data caching for offline access, even without an internet connection.

🛡️ Secure Token Storage – Safely store authentication tokens locally.

🎨 Clean UI – Simple, user-friendly design with clear transitions and modern aesthetics.

📁 Project Structure

https://github.com/user-attachments/assets/2eda2bac-5047-40a4-bda3-fb441d1f4af3


lib/
├── core/
│   ├── constants.dart
│   ├── dio_client.dart
│   └── local_storage.dart
├── features/
│   ├── auth/
│   │   ├── data/
│   │   │   ├── datasources/
│   │   │   │   └── auth_remote_data.dart
│   │   │   ├── models/
│   │   │   │   └── user_model.dart
│   │   │   └── repositories/
│   │   │       └── auth_repository.dart
│   │   ├── domain/
│   │   │   └── repositories/
│   │   │       └── auth_repository.dart
│   │   ├── cubit/
│   │   │   ├── auth_cubit.dart
│   │   │   └── auth_state.dart
│   │   ├── presentation/
│   │   │   ├── screens/
│   │   │   │   ├── login_page.dart
│   │   │   │   ├── otp_page.dart
│   │   │   │   ├── profile_page.dart
│   │   │   │   └── register_page.dart
│   │   │   └── widgets/
│   │   │       ├── customtextfield.dart
│   │   │       ├── rounded_input.dart
│   │   │       └── simple_snackbar.dart
├── app.dart

💻 Tech Stack
Technology	Purpose
Flutter	UI Framework
Dart	Main programming language
Dio	API client for fetching data from the server
image_picker	Fetch images for user profile
Hive	Local storage for caching data
Cubit	State management for authentication

🧪 Key Features Explained:-
🧑‍💻 Authentication Flow:-

Login with email and password, secure user authentication, and token management to ensure smooth access.

📦 Profile Management:-

Allow users to update their profile details and upload images, with real-time data synchronization and storage.

💾 Offline Support:-

Cache data locally for users to access their profiles even without internet connectivity.

🛡️ Secure Token Storage:-

Authentication tokens are securely stored, ensuring user sessions remain persistent.


👨‍💻 Author:-

Created by Ahmed Hany

📝 License

MIT License © 2025
