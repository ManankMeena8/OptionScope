# OptionScope – Real-Time Options Analytics Dashboard

## Version

1.0 (MVP)

---

# 1. Project Overview

## Project Name

OptionScope – Real-Time Options Analytics Dashboard

## Project Type

Full Stack Mobile Application

## Objective

Build a production-ready Flutter mobile application with a Node.js backend that fetches live option-chain data from Yahoo Finance and provides real-time analytics to simplify options market analysis.

The application is strictly an analytics platform.

It will:

- Fetch live market data
- Analyze option chains
- Visualize insights
- Help users understand market activity

The application will NOT:

- Execute trades
- Place orders
- Connect to brokers
- Provide financial advice

---

# 2. Technology Stack

## Frontend

- Flutter
- Dart
- Material Design 3
- Provider

## Backend

- Node.js
- Express.js

## Market Data

Yahoo Finance

## Storage (MVP)

SharedPreferences

## Future Storage

MongoDB

## Version Control

Git + GitHub

---

# 3. High Level Architecture

```
Flutter App
        │
        │ REST API
        ▼
Node.js Backend
        │
        │
Yahoo Finance
```

Flutter must NEVER communicate directly with Yahoo Finance.

The backend is responsible for

- Fetching data
- Processing
- Analytics
- Returning clean JSON

---

# 4. Target Users

- Retail Traders
- Beginner Traders
- Students
- Investors
- Financial Enthusiasts

---

# 5. Core Features

## Home

- Search stock
- Search index
- Recent searches

---

## Dashboard

Display

- Current Price
- Price Change
- Expiry
- Put Call Ratio
- Support
- Resistance
- Highest Call OI
- Highest Put OI
- Highest Volume
- Scanner Summary

---

## Option Chain

Display

CALL

- LTP
- OI
- Change OI
- Volume
- IV

Strike Price

PUT

- LTP
- OI
- Change OI
- Volume
- IV

Features

- Sorting
- Filtering
- Smooth scrolling

---

## Scanner

Scanner should detect

- OI Build-up
- OI Unwinding
- Volume Spike
- Strong Support
- Strong Resistance

---

## Watchlist

User can

- Add stock
- Remove stock
- View watchlist

Store locally.

No authentication.

---

## Charts

Include

- OI Bar Chart
- Volume Chart
- PCR Gauge
- Heatmap

---

# 6. Analytics

## Put Call Ratio

Formula

PCR = Total Put OI / Total Call OI

---

## Support

Support = Strike having highest Put OI

---

## Resistance

Resistance = Strike having highest Call OI

---

## Highest OI

Return

- Highest Call OI
- Highest Put OI

---

## Volume Spike

Detect

Current Volume > Average Volume × Threshold

---

## OI Build-up

Detect

High Increase in OI

---

## Scanner Summary

Generate

- Strong Bullish Signal
- Strong Bearish Signal
- Neutral

based on calculated values.

---

# 7. Backend Requirements

Folder Structure

```
backend/

src/

controllers/

routes/

services/

middleware/

utils/

config/

app.js

server.js

package.json
```

Create REST APIs

```
GET /api/test

GET /api/options/:ticker

GET /api/pcr/:ticker

GET /api/support-resistance/:ticker

GET /api/scanner/:ticker
```

Implement

- Error handling
- Validation
- Service layer
- Controller layer

Return clean JSON.

---

# 8. Flutter Requirements

Folder Structure

```
frontend/

lib/

models/

providers/

screens/

services/

widgets/

theme/

utils/
```

Screens

- Splash
- Home
- Dashboard
- Option Chain
- Scanner
- Watchlist

Use

- Provider
- Material 3
- Responsive UI

---

# 9. UI Guidelines

Design inspiration

Modern FinTech applications.

Requirements

- Clean cards
- Rounded corners
- Material 3
- Responsive
- Smooth animations
- Dark mode ready

---

# 10. Error Handling

Handle

- Invalid ticker
- API timeout
- Internet unavailable
- Empty option chain
- Yahoo Finance unavailable

Display meaningful messages.

---

# 11. Code Quality

Follow

- Modular Architecture
- Separation of Concerns
- Reusable Widgets
- Reusable Services
- Consistent Naming
- Clean Code
- Avoid Duplicate Logic

---

# 12. Performance

Backend

- Minimize API calls
- Use async/await
- Avoid blocking operations

Frontend

- Lazy loading
- Efficient scrolling
- Lightweight widgets

---

# 13. Future Scope

Not part of MVP.

Future features

- Authentication
- MongoDB
- Historical Data
- Alerts
- Push Notifications
- Greeks
- IV Analysis
- Volatility Smile
- Volatility Surface
- Option Mispricing Detection
- Portfolio Scanner
- AI Market Insights

---

# 14. Deliverables

Generate

- Complete Flutter App
- Complete Node Backend
- Folder Structure
- Production Ready Code
- REST APIs
- README
- Installation Guide

---

# 15. Cursor Instructions

This document is the project's source of truth.

Always follow this document.

Do NOT invent additional features.

Do NOT modify project architecture.

Do NOT create unnecessary folders.

Do NOT use placeholder implementations.

Always produce production-quality code.

Whenever implementing a feature,

- use the existing folder structure,
- explain architectural choices,
- create all required files,
- keep the code modular.

Never generate tutorial code.

Generate code that is suitable for a real software project.

---

# 16. Development Order

The application should be implemented in the following order.

1. Backend Setup
2. Yahoo Finance Integration
3. REST APIs
4. Flutter Project Setup
5. Home Screen
6. Dashboard
7. Option Chain
8. Analytics Engine
9. Scanner
10. Charts
11. Watchlist
12. UI Polish
13. Testing
14. Final Refactoring

Do not skip any phase.

Complete one phase before moving to the next.

# 17. Resume Objectives

The purpose of this project is to demonstrate:

- Flutter Mobile Development
- Node.js Backend Development
- REST API Design
- Financial Data Processing
- Real-time Data Integration
- State Management
- Clean Architecture
- JSON Parsing
- Asynchronous Programming
- Data Visualization

The project should prioritize clean architecture, maintainability, and code readability over adding excessive features.

The MVP should be fully functional and interview-ready.