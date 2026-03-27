# AuraCare - Your Personal Health Companion

## Overview

AuraCare is a Flutter-based mobile application designed to assist users in managing their health and well-being, with a focus on medication reminders, appointments, and health monitoring. The app aims to provide a simple and intuitive interface for users to keep track of their health-related tasks and activities.

## Style and Design

- **Theme:** The app uses a modern and clean design with a focus on readability and ease of use. The default theme is light mode.
- **Colors:** The primary color scheme is based on a calming blue, with accents of green and yellow for different types of reminders.
- **Typography:** The app uses the Poppins font for its clean and modern look.

## Features

### 1. Reminders

- **Medication Reminders:** Users can set reminders for their medications, with options for frequency (once, twice, or thrice a day), start date, and time.
- **Appointment Reminders:** Users can create reminders for their doctor's appointments, including a description, appointment date and time, clinic/hospital name, and location.
- **Health Monitoring Reminders:** Users can set reminders for various health checks, such as blood pressure, blood sugar, heart rate, and weight. These reminders can be set to recur daily.

### 2. History

The app will keep a history of all the reminders and health-related activities, allowing users to track their progress and share it with their doctors.

### 3. Settings

- **Theme:** Users can switch between light and dark themes.
- **Language:** The app will support multiple languages.

## Current Task: Default to Light Mode

I have successfully changed the default theme of the application to light mode. This was achieved by modifying the `ThemeProvider` to initialize with `ThemeMode.light` instead of `ThemeMode.system`.
