# Smart Mess System API Specification

## 🔗 Base URL
```
Development: http://localhost:8000/api/v1
Production: https://api.smartmess.com/v1
```

## 🔐 Authentication
All API endpoints require authentication using JWT tokens.

### Authentication Endpoints

#### POST /auth/login
Login with username/email and password.
```json
{
  "username": "student123",
  "password": "securepassword"
}
```

#### POST /auth/register
Register a new user account.
```json
{
  "username": "student123",
  "email": "student@university.edu",
  "password": "securepassword",
  "first_name": "John",
  "last_name": "Doe",
  "user_type": "student",
  "hostel_id": 1,
  "room_number": "A-101"
}
```

#### POST /auth/refresh
Refresh JWT token.

#### POST /auth/logout
Logout and invalidate token.

## 👤 User Management

#### GET /users/profile
Get current user profile information.

#### PUT /users/profile
Update user profile.

#### GET /users/dietary-preferences
Get user's dietary restrictions and preferences.

#### PUT /users/dietary-preferences
Update dietary restrictions.

## 🍽️ Menu & Meals

#### GET /menus/current
Get current week's menu for user's hostel.
```json
{
  "week_start": "2024-01-15",
  "week_end": "2024-01-21",
  "meals": [
    {
      "date": "2024-01-15",
      "breakfast": {
        "id": 1,
        "name": "Poha with Tea",
        "description": "Traditional flattened rice with vegetables",
        "nutrition": {
          "calories": 320,
          "protein": 8.5,
          "carbs": 58.2,
          "fat": 7.1
        }
      }
    }
  ]
}
```

#### GET /menus/upcoming
Get next week's planned menu.

#### GET /meals/{meal_id}
Get detailed information about a specific meal.

#### GET /meals/{meal_id}/nutrition
Get detailed nutritional information for a meal.

## 📝 Feedback System

#### POST /feedback
Submit feedback for a meal.
```json
{
  "menu_item_id": 123,
  "overall_rating": 4,
  "taste_rating": 4,
  "quantity_rating": 3,
  "presentation_rating": 4,
  "comments": "Good taste but portion was small",
  "is_anonymous": false,
  "photos": ["base64_encoded_image"]
}
```

#### GET /feedback/my-feedback
Get user's feedback history.

#### GET /feedback/{feedback_id}
Get specific feedback details.

#### PUT /feedback/{feedback_id}
Update existing feedback (within 24 hours).

#### DELETE /feedback/{feedback_id}
Delete feedback (within 1 hour).

## 📊 Analytics & Reports (Admin Only)

#### GET /analytics/feedback-summary
Get aggregated feedback statistics.
```json
{
  "period": "last_7_days",
  "total_feedback": 1250,
  "average_rating": 3.8,
  "satisfaction_trend": [3.2, 3.5, 3.8, 4.1, 3.9, 3.7, 3.8],
  "top_complaints": [
    {"issue": "portion_size", "count": 45},
    {"issue": "taste", "count": 32}
  ]
}
```

#### GET /analytics/meal-performance
Get performance metrics for specific meals.

#### GET /analytics/nutrition-analysis
Get nutritional analysis reports.

#### GET /analytics/waste-reports
Get food waste analysis and trends.

## 🤖 AI Recommendations (Admin Only)

#### GET /ai/menu-recommendations
Get AI-generated menu recommendations.
```json
{
  "recommendations": [
    {
      "meal_type": "lunch",
      "date": "2024-01-20",
      "recommended_meal": {
        "id": 45,
        "name": "Rajma Rice Bowl",
        "confidence_score": 0.87,
        "predicted_satisfaction": 4.2,
        "reasoning": "High protein content, popular in past feedback"
      }
    }
  ]
}
```

#### POST /ai/analyze-feedback
Trigger AI analysis of recent feedback.

#### GET /ai/sentiment-trends
Get sentiment analysis trends over time.

## 🏪 Inventory Management (Admin Only)

#### GET /inventory/current-stock
Get current inventory levels.

#### POST /inventory/purchase-order
Create new purchase order.

#### GET /inventory/low-stock-alerts
Get items below minimum threshold.

#### PUT /inventory/{item_id}/update-stock
Update inventory levels.

## 📈 Nutrition Database

#### GET /nutrition/food-items
Search food items database.

#### GET /nutrition/food-items/{item_id}
Get detailed nutrition information for food item.

#### POST /nutrition/recipe-analysis
Analyze nutrition for custom recipe.

## 🔔 Notifications

#### GET /notifications
Get user notifications.

#### PUT /notifications/{notification_id}/read
Mark notification as read.

#### POST /notifications/preferences
Update notification preferences.

## 📱 Mobile App Specific

#### GET /mobile/quick-feedback
Get simplified feedback form for mobile.

#### POST /mobile/photo-feedback
Submit photo-based feedback.

#### GET /mobile/today-menu
Get today's menu optimized for mobile display.

## 🚨 Error Responses

All endpoints return standardized error responses:

```json
{
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Invalid input data",
    "details": {
      "field": "rating",
      "issue": "Rating must be between 1 and 5"
    }
  },
  "timestamp": "2024-01-15T10:30:00Z",
  "request_id": "req_123456789"
}
```

### Common Error Codes
- `AUTHENTICATION_REQUIRED`: 401 - User not authenticated
- `PERMISSION_DENIED`: 403 - User lacks required permissions
- `RESOURCE_NOT_FOUND`: 404 - Requested resource doesn't exist
- `VALIDATION_ERROR`: 400 - Invalid input data
- `RATE_LIMIT_EXCEEDED`: 429 - Too many requests
- `INTERNAL_ERROR`: 500 - Server error

## 📋 Rate Limiting
- General API calls: 100 requests per minute per user
- Feedback submission: 10 requests per minute per user
- Photo uploads: 5 requests per minute per user
- Analytics endpoints: 20 requests per minute per admin

## 🔄 Pagination
List endpoints support pagination:
```
GET /feedback/my-feedback?page=2&limit=20
```

Response includes pagination metadata:
```json
{
  "data": [...],
  "pagination": {
    "current_page": 2,
    "total_pages": 15,
    "total_items": 300,
    "items_per_page": 20,
    "has_next": true,
    "has_previous": true
  }
}
```
