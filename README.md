<div align="center">

# 🎯 Chrona: AI-Powered Goal Tracker

**Turn your biggest ambitions into actionable, daily milestones—intelligently.**

[![Flutter](https://img.shields.io/badge/Flutter-%2302569B.svg?logo=flutter&logoColor=white)](https://flutter.dev/)
[![Dart](https://img.shields.io/badge/Dart-%230175C2.svg?logo=dart&logoColor=white)](https://dart.dev/)
[![Gemini AI](https://img.shields.io/badge/Gemini_AI-%234285F4.svg?logo=google&logoColor=white)](https://ai.google.dev/)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

</div>

---

## ✨ Overview

Stop feeling overwhelmed by monumental goals. **Chrona** is a modern, premium Flutter application that leverages the power of **Google's Gemini AI** to automatically decompose your massive objectives into a structured, step-by-step daily plan. 

What makes Chrona unique is its context-awareness. It doesn't just give you a list of tasks; it optimizes your daily plans based on your **available energy levels** and **priorities**, helping you build consistency without the burnout.

---

## 🚀 Key Features

*   🤖 **AI-Driven Goal Decomposition:** Simply tell Chrona your ultimate goal, and its integrated Gemini AI will intelligently break it down into manageable milestones and daily tasks.
*   ⚡ **Energy-Aware Scheduling:** Tasks are assigned energy level requirements (Low, Medium, High). Chrona helps you schedule your day respecting your mental and physical capacity.
*   📊 **Progress & Insights:** Beautiful, intuitive visualizations to track your daily completions, milestone progress, and overall journey.
*   🎨 **Premium Dark Mode UI:** A meticulously crafted, distraction-free aesthetic built to keep you focused purely on your progress.
*   📅 **Daily Action Plans:** Wake up to a pre-organized daily schedule that guides you precisely on what to do next.

---

## 🛠️ Tech Stack

*   **Framework:** [Flutter](https://flutter.dev/) (Dart)
*   **State Management:** [Riverpod](https://riverpod.dev/) for robust, scalable state distribution.
*   **Local Storage:** [sqflite](https://pub.dev/packages/sqflite) for fast, offline-first data persistence.
*   **AI Integration:** Google Generative AI (Gemini API) for intelligent task processing.

---

## 📦 Getting Started

### Prerequisites

*   Flutter SDK (latest stable release)
*   Dart SDK
*   A Gemini API Key (Get one from [Google AI Studio](https://aistudio.google.com/))

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/MukhtarAli990/Chrona.git
   cd Chrona
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure the AI (Crucial Step)**
   * Locate `lib/domain/services/gemini_decomposition_service.dart`.
   * Replace the placeholder API key with your actual Gemini API key:
     ```dart
     static const String _apiKey = 'YOUR_API_KEY_HERE'; // Add your key here!
     ```
   * *Note: The API key is not included in this repository for security reasons.*

4. **Run the app**
   ```bash
   flutter run
   ```

---

## 📸 Screenshots
*(Coming soon - feel free to add your own screenshots here!)*

---

## 🤝 Contributing

Contributions, issues, and feature requests are welcome! Feel free to check the [issues page](https://github.com/MukhtarAli990/Chrona/issues).

1. Fork the Project
2. Create your Feature Branch (`git checkout -b feature/AmazingFeature`)
3. Commit your Changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the Branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

---

## 📝 License

Distributed under the MIT License. See `LICENSE` for your specific licensing details.

---

<div align="center">
  <b>Built with ❤️ and Flutter</b>
</div>
