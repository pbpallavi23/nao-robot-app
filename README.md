# NAO Robot Control App
A Flutter mobile application with a NAO humanoid robot, allowing users to control robot behaviours such as speech, awareness, and movement through a simple mobile interface.
This project demonstrates a full-stack system where a mobile app communicates with a backend API to control a physical robot in real time.

### Architecture
Flutter App (Frontend)  
↓  
Flask API (Python Backend)  
↓  
NAOqi SDK (Robot Control)  
↓  
NAO Robot  

## Features
- Mobile app built with Flutter  
- REST API using Flask  
- Real-time communication with NAO robot  
- Text-to-speech functionality  
- Basic awareness and interaction controls  
- Simple UI for sending commands  

## Technologies Used
### Frontend
- Flutter (Dart)
### Backend
- Python  
- Flask  
### Robot Integration
- NAOqi SDK (`qi` library)

## Installation & Setup

### 1. Clone the repository
```bash
git clone https://github.com/pbpallvi23/nao-robot-app.git
cd nao-robot-app
```
### 2. Install required dependencies
```bash
pip install flask
```
### 3. Configure robot connection
- Open connect.py and update 'NAO_IP' and 'NAO_PORT'
```bash
python connect.py
```
### 4. Install flutter dependencies
```bash
flutter pub get
```
### 5. Run flutter app 
```bash
flutter run
```
