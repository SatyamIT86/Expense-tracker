# Expense Manager

A premium Flutter application for tracking expenses with advanced sorting, filtering, data visualization, and multi-currency support.

## Features

- **📊 Data Visualization**: Beautiful Pie and Bar charts to track spending by category and monthly trends using `fl_chart`.
- **🔍 Advanced Filtering**: Filter expenses by category, date range, or search by payee, notes, and tags.
- **↕️ Smart Sorting**: Sort expenses by date, amount, or category.
- **💱 Multi-Currency Support**: Real-time currency conversion for USD, CAD, and INR using a financial API.
- **✨ Premium UI/UX**: Modern design with smooth animations powered by `flutter_animate`.
- **🔒 Environment Safety**: Sensitive API keys are managed securely via `.env` files.

## Tech Stack

- **Flutter / Dart**
- **Provider** (State Management)
- **LocalStorage** (Offline persistence)
- **fl_chart** (Data Visualization)
- **flutter_animate** (UI Animations)
- **http** (API Integration)
- **flutter_dotenv** (Environment variables)

## Setup Instructions

1. **Clone the repository**
2. **Install dependencies**:
   ```bash
   flutter pub get
   ```
3. **Environment Setup**:
   - Create a `.env` file in the root directory.
   - Copy the contents from `.env.example`.
   - Add your [ExchangeRate-API](https://www.exchangerate-api.com/) key to `CURRENCY_API_KEY`.
4. **Run the app**:
   ```bash
   flutter run
   ```

## Project Structure

- `lib/models`: Data models for Expenses, Categories, and Tags.
- `lib/provider`: State management logic for expenses and settings.
- `lib/screens`: UI screens including Home, Statistics, and Management.
- `lib/services`: External services like Currency API integration.
