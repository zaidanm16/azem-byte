# Azem-Byte API Request & Response Examples

Dokumen ini menyediakan contoh konkret untuk permintaan dan respons API di seluruh arsitektur Azem-Byte. Ini dibagi menjadi dua bagian utama: API publik yang diekspos melalui Kong Gateway dan API internal berbasis gRPC untuk komunikasi service-to-service.

---

## 1. Public HTTP/REST APIs (via Kong Gateway)

Bagian ini mencakup contoh untuk API yang dapat diakses oleh klien eksternal seperti browser atau aplikasi seluler. Semua permintaan ini masuk melalui Kong API Gateway dan menggunakan autentikasi JWT.

### 1.1 User Service APIs

#### 1.1.1 User Registration

**Request:**

```http
POST /api/auth/register
Content-Type: application/json

{
  "email": "john.doe@example.com",
  "username": "johndoe",
  "password": "SecurePass123!",
  "full_name": "John Doe"
}
```

**Response:**

```json
{
  "success": true,
  "data": {
    "user_id": "550e8400-e29b-41d4-a716-446655440010",
    "email": "john.doe@example.com",
    "username": "johndoe",
    "verification_required": true
  },
  "message": "Registration successful. Please check your email for verification."
}
```

#### 1.1.2 User Login

**Request:**

```http
POST /api/auth/login
Content-Type: application/json

{
  "identifier": "johndoe",
  "password": "SecurePass123!"
}
```

**Response:**

```json
{
  "success": true,
  "data": {
    "tokens": {
      "access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
      "refresh_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
      "expires_in": 3600
    },
    "user": {
      "id": "550e8400-e29b-41d4-a716-446655440010",
      "email": "john.doe@example.com",
      "username": "johndoe"
    }
  }
}
```

#### 1.1.3 Get User Profile

**Request:**

```http
GET /api/users/profile
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

**Response:**

```json
{
  "success": true,
  "data": {
    "id": "550e8400-e29b-41d4-a716-446655440010",
    "email": "john.doe@example.com",
    "username": "johndoe",
    "full_name": "John Doe",
    "phone": "+62812345678",
    "created_at": "2024-01-15T10:30:00Z",
    "updated_at": "2024-01-20T14:45:00Z"
  }
}
```

#### 1.1.4 Update User Profile

**Request:**

```http
PUT /api/users/profile
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
Content-Type: application/json

{
  "full_name": "John Smith Doe",
  "phone": "+62812345679"
}
```

**Response:**

```json
{
  "success": true,
  "data": {
    "id": "550e8400-e29b-41d4-a716-446655440010",
    "email": "john.doe@example.com",
    "username": "johndoe",
    "full_name": "John Smith Doe",
    "phone": "+62812345679",
    "updated_at": "2024-01-21T09:15:00Z"
  },
  "message": "Profile updated successfully"
}
```

#### 1.1.5 Get User Addresses

**Request:**

```http
GET /api/users/addresses
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

**Response:**

```json
{
  "success": true,
  "data": {
    "addresses": [
      {
        "id": "addr-550e8400-e29b-41d4",
        "label": "Home",
        "recipient_name": "John Doe",
        "phone": "+62812345678",
        "address_line": "Jl. Sudirman No. 123",
        "city": "Jakarta",
        "postal_code": "12190",
        "is_default": true
      },
      {
        "id": "addr-550e8400-e29b-41d5",
        "label": "Office",
        "recipient_name": "John Doe",
        "phone": "+62812345678",
        "address_line": "Jl. Thamrin No. 456",
        "city": "Jakarta",
        "postal_code": "10230",
        "is_default": false
      }
    ]
  }
}
```

#### 1.1.6 Add User Address

**Request:**

```http
POST /api/users/addresses
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
Content-Type: application/json

{
  "label": "Parents House",
  "recipient_name": "John Doe",
  "phone": "+62812345678",
  "address_line": "Jl. Merdeka No. 789",
  "city": "Bandung",
  "postal_code": "40111",
  "is_default": false
}
```

**Response:**

```json
{
  "success": true,
  "data": {
    "id": "addr-550e8400-e29b-41d6",
    "label": "Parents House",
    "recipient_name": "John Doe",
    "phone": "+62812345678",
    "address_line": "Jl. Merdeka No. 789",
    "city": "Bandung",
    "postal_code": "40111",
    "is_default": false,
    "created_at": "2024-01-21T10:30:00Z"
  },
  "message": "Address added successfully"
}
```

### 1.2 Product Service APIs

#### 1.2.1 List All Products

**Request:**

```http
GET /api/products?page=1&limit=10&category=laptop&sort=price_asc&min_price=10000000&max_price=50000000
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

**Response:**

```json
{
  "success": true,
  "data": {
    "products": [
      {
        "id": "550e8400-e29b-41d4-a716-446655440001",
        "name": "ASUS ROG Zephyrus G14 2024",
        "price": 25999000,
        "original_price": 28999000,
        "discount_percentage": 10,
        "image": "https://cdn.azem-byte.com/products/asus-rog-g14-1.jpg",
        "rating": 4.8,
        "review_count": 156,
        "category": "laptop",
        "brand": "ASUS",
        "stock_status": "in_stock"
      },
      {
        "id": "550e8400-e29b-41d4-a716-446655440002",
        "name": "MacBook Pro 14-inch M3",
        "price": 32999000,
        "original_price": 32999000,
        "discount_percentage": 0,
        "image": "https://cdn.azem-byte.com/products/macbook-pro-14-1.jpg",
        "rating": 4.9,
        "review_count": 89,
        "category": "laptop",
        "brand": "Apple",
        "stock_status": "in_stock"
      }
    ],
    "pagination": {
      "page": 1,
      "limit": 10,
      "total_items": 156,
      "total_pages": 16,
      "has_next": true,
      "has_prev": false
    },
    "filters": {
      "applied": {
        "category": "laptop",
        "min_price": 10000000,
        "max_price": 50000000,
        "sort": "price_asc"
      },
      "available": {
        "categories": ["laptop", "smartphone", "tablet"],
        "brands": ["ASUS", "Apple", "Dell", "HP"],
        "price_range": {
          "min": 5000000,
          "max": 75000000
        }
      }
    }
  }
}
```

#### 1.2.2 Get Product Detail

**Request:**

```http
GET /api/products/550e8400-e29b-41d4-a716-446655440001
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

**Response:**

```json
{
  "success": true,
  "data": {
    "id": "550e8400-e29b-41d4-a716-446655440001",
    "name": "ASUS ROG Zephyrus G14 2024",
    "description": "Gaming laptop dengan prosesor AMD Ryzen 9 dan GPU RTX 4070",
    "price": 25999000,
    "original_price": 28999000,
    "discount_percentage": 10,
    "currency": "IDR",
    "images": [
      "https://cdn.azem-byte.com/products/asus-rog-g14-1.jpg",
      "https://cdn.azem-byte.com/products/asus-rog-g14-2.jpg",
      "https://cdn.azem-byte.com/products/asus-rog-g14-3.jpg"
    ],
    "category": {
      "id": "cat-laptop",
      "name": "Laptop",
      "slug": "laptop"
    },
    "brand": {
      "id": "brand-asus",
      "name": "ASUS",
      "slug": "asus"
    },
    "specifications": {
      "processor": "AMD Ryzen 9 7940HS",
      "memory": "32GB DDR5",
      "storage": "1TB SSD",
      "graphics": "NVIDIA RTX 4070",
      "display": "14-inch QHD+ 165Hz",
      "weight": "1.65 kg"
    },
    "variants": [
      {
        "id": "var-asus-g14-32gb",
        "name": "32GB RAM / 1TB SSD",
        "price": 25999000,
        "stock": 15,
        "sku": "ASUS-G14-32-1TB"
      },
      {
        "id": "var-asus-g14-16gb",
        "name": "16GB RAM / 512GB SSD",
        "price": 22999000,
        "stock": 8,
        "sku": "ASUS-G14-16-512"
      }
    ],
    "rating": {
      "average": 4.8,
      "count": 156,
      "distribution": {
        "5": 98,
        "4": 45,
        "3": 10,
        "2": 2,
        "1": 1
      }
    },
    "stock_info": {
      "status": "in_stock",
      "quantity": 23,
      "reserved": 5,
      "available": 18
    },
    "shipping": {
      "free_shipping": true,
      "estimated_days": "2-3",
      "weight": 2500
    },
    "created_at": "2024-01-10T08:00:00Z",
    "updated_at": "2024-01-20T16:30:00Z"
  }
}
```

#### 1.2.3 Search Products

**Request:**

```http
GET /api/products/search?q=gaming+laptop&category=laptop&min_price=20000000&page=1&limit=12
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

**Response:**

```json
{
  "success": true,
  "data": {
    "query": "gaming laptop",
    "results": [
      {
        "id": "550e8400-e29b-41d4-a716-446655440001",
        "name": "ASUS ROG Zephyrus G14 2024",
        "price": 25999000,
        "image": "https://cdn.azem-byte.com/products/asus-rog-g14-1.jpg",
        "rating": 4.8,
        "review_count": 156,
        "relevance_score": 0.95,
        "highlight": "Gaming laptop dengan prosesor AMD Ryzen 9"
      }
    ],
    "suggestions": [
      "gaming laptop asus",
      "gaming laptop murah",
      "laptop gaming rtx"
    ],
    "pagination": {
      "page": 1,
      "limit": 12,
      "total_items": 45,
      "total_pages": 4
    }
  }
}
```

#### 1.2.4 Get Categories

**Request:**

```http
GET /api/categories
```

**Response:**

```json
{
  "success": true,
  "data": {
    "categories": [
      {
        "id": "cat-laptop",
        "name": "Laptop",
        "slug": "laptop",
        "image": "https://cdn.azem-byte.com/categories/laptop.jpg",
        "product_count": 156,
        "subcategories": [
          {
            "id": "cat-gaming-laptop",
            "name": "Gaming Laptop",
            "slug": "gaming-laptop",
            "product_count": 45
          },
          {
            "id": "cat-business-laptop",
            "name": "Business Laptop",
            "slug": "business-laptop",
            "product_count": 67
          }
        ]
      },
      {
        "id": "cat-smartphone",
        "name": "Smartphone",
        "slug": "smartphone",
        "image": "https://cdn.azem-byte.com/categories/smartphone.jpg",
        "product_count": 234,
        "subcategories": []
      }
    ]
  }
}
```

### 1.3 Cart Service APIs

#### 1.3.1 Get Cart Items

**Request:**

```http
GET /api/cart
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

**Response:**

```json
{
  "success": true,
  "data": {
    "cart_id": "cart-550e8400-e29b-41d4",
    "user_id": "550e8400-e29b-41d4-a716-446655440010",
    "items": [
      {
        "id": "item-1",
        "product_id": "550e8400-e29b-41d4-a716-446655440001",
        "variant_id": "var-asus-g14-32gb",
        "product_name": "ASUS ROG Zephyrus G14 2024",
        "variant_name": "32GB RAM / 1TB SSD",
        "price_per_unit": 25999000,
        "quantity": 1,
        "subtotal": 25999000,
        "image": "https://cdn.azem-byte.com/products/asus-rog-g14-1.jpg",
        "stock_available": 18,
        "added_at": "2024-01-21T10:15:00Z"
      },
      {
        "id": "item-2",
        "product_id": "550e8400-e29b-41d4-a716-446655440003",
        "variant_id": null,
        "product_name": "Logitech MX Master 3S",
        "variant_name": null,
        "price_per_unit": 1499000,
        "quantity": 2,
        "subtotal": 2998000,
        "image": "https://cdn.azem-byte.com/products/logitech-mx-master-3s.jpg",
        "stock_available": 25,
        "added_at": "2024-01-21T11:30:00Z"
      }
    ],
    "summary": {
      "item_count": 3,
      "unique_items": 2,
      "subtotal": 28997000,
      "tax": 2899700,
      "shipping": 0,
      "total": 31896700,
      "currency": "IDR"
    },
    "updated_at": "2024-01-21T11:30:00Z"
  }
}
```

#### 1.3.2 Add Item to Cart

**Request:**

```http
POST /api/cart/add
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
Content-Type: application/json

{
  "product_id": "550e8400-e29b-41d4-a716-446655440004",
  "variant_id": "var-iphone-15-256gb",
  "quantity": 1
}
```

**Response:**

```json
{
  "success": true,
  "data": {
    "item": {
      "id": "item-3",
      "product_id": "550e8400-e29b-41d4-a716-446655440004",
      "variant_id": "var-iphone-15-256gb",
      "product_name": "iPhone 15",
      "variant_name": "256GB",
      "price_per_unit": 15999000,
      "quantity": 1,
      "subtotal": 15999000,
      "image": "https://cdn.azem-byte.com/products/iphone-15-1.jpg",
      "added_at": "2024-01-21T12:00:00Z"
    },
    "cart_summary": {
      "item_count": 4,
      "unique_items": 3,
      "subtotal": 44996000,
      "total": 47895600
    }
  },
  "message": "Item added to cart successfully"
}
```

#### 1.3.3 Update Cart Item Quantity

**Request:**

```http
PUT /api/cart/update/item-2
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
Content-Type: application/json

{
  "quantity": 3
}
```

**Response:**

```json
{
  "success": true,
  "data": {
    "item": {
      "id": "item-2",
      "product_id": "550e8400-e29b-41d4-a716-446655440003",
      "product_name": "Logitech MX Master 3S",
      "price_per_unit": 1499000,
      "quantity": 3,
      "subtotal": 4497000,
      "updated_at": "2024-01-21T12:15:00Z"
    },
    "cart_summary": {
      "item_count": 5,
      "unique_items": 3,
      "subtotal": 46495000,
      "total": 49414500
    }
  },
  "message": "Cart item updated successfully"
}
```

#### 1.3.4 Remove Item from Cart

**Request:**

```http
DELETE /api/cart/remove/item-3
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

**Response:**

```json
{
  "success": true,
  "data": {
    "removed_item_id": "item-3",
    "cart_summary": {
      "item_count": 4,
      "unique_items": 2,
      "subtotal": 30496000,
      "total": 32427600
    }
  },
  "message": "Item removed from cart successfully"
}
```

#### 1.3.5 Clear Cart

**Request:**

```http
DELETE /api/cart/clear
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

**Response:**

```json
{
  "success": true,
  "data": {
    "cart_id": "cart-550e8400-e29b-41d4",
    "items_removed": 4,
    "cart_summary": {
      "item_count": 0,
      "unique_items": 0,
      "subtotal": 0,
      "total": 0
    }
  },
  "message": "Cart cleared successfully"
}
```

### 1.4 Order Service APIs

#### 1.4.1 Create Order

**Request:**

```http
POST /api/orders/create
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
Content-Type: application/json

{
  "shipping_address_id": "addr-550e8400-e29b-41d4",
  "payment_method_token": "pm_1234567890abcdef",
  "notes": "Please handle with care"
}
```

**Response:**

```json
{
  "success": true,
  "data": {
    "order": {
      "id": "order-550e8400-e29b-41d4-a716-446655440100",
      "order_number": "AZB-2024-000001",
      "status": "pending",
      "user_id": "550e8400-e29b-41d4-a716-446655440010",
      "items": [
        {
          "product_id": "550e8400-e29b-41d4-a716-446655440001",
          "product_name": "ASUS ROG Zephyrus G14 2024",
          "variant_name": "32GB RAM / 1TB SSD",
          "quantity": 1,
          "price_per_unit": 25999000,
          "subtotal": 25999000
        },
        {
          "product_id": "550e8400-e29b-41d4-a716-446655440003",
          "product_name": "Logitech MX Master 3S",
          "quantity": 3,
          "price_per_unit": 1499000,
          "subtotal": 4497000
        }
      ],
      "shipping_address": {
        "recipient_name": "John Doe",
        "phone": "+62812345678",
        "address_line": "Jl. Sudirman No. 123",
        "city": "Jakarta",
        "postal_code": "12190"
      },
      "pricing": {
        "subtotal": 30496000,
        "tax": 3049600,
        "shipping": 0,
        "total": 33545600,
        "currency": "IDR"
      },
      "payment": {
        "status": "pending",
        "method": "credit_card",
        "payment_id": null
      },
      "notes": "Please handle with care",
      "created_at": "2024-01-21T13:00:00Z",
      "estimated_delivery": "2024-01-24T17:00:00Z"
    }
  },
  "message": "Order created successfully"
}
```

#### 1.4.2 Get Order History

**Request:**

```http
GET /api/orders?page=1&limit=10&status=all
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

**Response:**

```json
{
  "success": true,
  "data": {
    "orders": [
      {
        "id": "order-550e8400-e29b-41d4-a716-446655440100",
        "order_number": "AZB-2024-000001",
        "status": "shipped",
        "total": 33545600,
        "currency": "IDR",
        "item_count": 4,
        "created_at": "2024-01-21T13:00:00Z",
        "estimated_delivery": "2024-01-24T17:00:00Z",
        "tracking_number": "JNE123456789"
      },
      {
        "id": "order-550e8400-e29b-41d4-a716-446655440099",
        "order_number": "AZB-2024-000002",
        "status": "delivered",
        "total": 15999000,
        "currency": "IDR",
        "item_count": 1,
        "created_at": "2024-01-18T10:30:00Z",
        "delivered_at": "2024-01-20T14:15:00Z"
      }
    ],
    "pagination": {
      "page": 1,
      "limit": 10,
      "total_items": 12,
      "total_pages": 2
    },
    "summary": {
      "total_orders": 12,
      "total_spent": 245678000,
      "status_counts": {
        "pending": 1,
        "paid": 2,
        "shipped": 3,
        "delivered": 5,
        "cancelled": 1
      }
    }
  }
}
```

#### 1.4.3 Get Order Detail

**Request:**

```http
GET /api/orders/order-550e8400-e29b-41d4-a716-446655440100
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

**Response:**

```json
{
  "success": true,
  "data": {
    "order": {
      "id": "order-550e8400-e29b-41d4-a716-446655440100",
      "order_number": "AZB-2024-000001",
      "status": "shipped",
      "user_id": "550e8400-e29b-41d4-a716-446655440010",
      "items": [
        {
          "id": "order-item-1",
          "product_id": "550e8400-e29b-41d4-a716-446655440001",
          "product_name": "ASUS ROG Zephyrus G14 2024",
          "variant_name": "32GB RAM / 1TB SSD",
          "image": "https://cdn.azem-byte.com/products/asus-rog-g14-1.jpg",
          "quantity": 1,
          "price_per_unit": 25999000,
          "subtotal": 25999000,
          "status": "shipped"
        },
        {
          "id": "order-item-2",
          "product_id": "550e8400-e29b-41d4-a716-446655440003",
          "product_name": "Logitech MX Master 3S",
          "image": "https://cdn.azem-byte.com/products/logitech-mx-master-3s.jpg",
          "quantity": 3,
          "price_per_unit": 1499000,
          "subtotal": 4497000,
          "status": "shipped"
        }
      ],
      "shipping_address": {
        "recipient_name": "John Doe",
        "phone": "+62812345678",
        "address_line": "Jl. Sudirman No. 123",
        "city": "Jakarta",
        "postal_code": "12190"
      },
      "pricing": {
        "subtotal": 30496000,
        "tax": 3049600,
        "shipping": 0,
        "discount": 0,
        "total": 33545600,
        "currency": "IDR"
      },
      "payment": {
        "status": "paid",
        "method": "credit_card",
        "payment_id": "pay_1234567890abcdef",
        "paid_at": "2024-01-21T13:05:00Z"
      },
      "shipping": {
        "method": "JNE Regular",
        "tracking_number": "JNE123456789",
        "shipped_at": "2024-01-22T09:00:00Z",
        "estimated_delivery": "2024-01-24T17:00:00Z"
      },
      "timeline": [
        {
          "status": "pending",
          "timestamp": "2024-01-21T13:00:00Z",
          "description": "Order created"
        },
        {
          "status": "paid",
          "timestamp": "2024-01-21T13:05:00Z",
          "description": "Payment confirmed"
        },
        {
          "status": "preparing",
          "timestamp": "2024-01-21T15:30:00Z",
          "description": "Order is being prepared"
        },
        {
          "status": "shipped",
          "timestamp": "2024-01-22T09:00:00Z",
          "description": "Order shipped with JNE"
        }
      ],
      "notes": "Please handle with care",
      "created_at": "2024-01-21T13:00:00Z",
      "updated_at": "2024-01-22T09:00:00Z"
    }
  }
}
```

#### 1.4.4 Cancel Order

**Request:**

```http
PUT /api/orders/order-550e8400-e29b-41d4-a716-446655440100/cancel
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
Content-Type: application/json

{
  "reason": "Changed my mind",
  "details": "Found a better deal elsewhere"
}
```

**Response:**

```json
{
  "success": true,
  "data": {
    "order_id": "order-550e8400-e29b-41d4-a716-446655440100",
    "status": "cancelled",
    "cancellation": {
      "reason": "Changed my mind",
      "details": "Found a better deal elsewhere",
      "cancelled_at": "2
```

024-01-21T14:30:00Z",
"refund_status": "processing",
"estimated_refund_days": "3-5"
},
"refund": {
"amount": 33545600,
"currency": "IDR",
"method": "original_payment_method"
}
},
"message": "Order cancelled successfully. Refund will be processed within 3-5 business days."
}

````

### 1.5 Review Service APIs

#### 1.5.1 Get Product Reviews

**Request:**
```http
GET /api/reviews/product/550e8400-e29b-41d4-a716-446655440001?page=1&limit=10&sort=newest
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
````

**Response:**

```json
{
  "success": true,
  "data": {
    "product_id": "550e8400-e29b-41d4-a716-446655440001",
    "reviews": [
      {
        "id": "review-550e8400-e29b-41d4-a716-446655440200",
        "user": {
          "id": "550e8400-e29b-41d4-a716-446655440011",
          "username": "techreview123",
          "avatar": "https://cdn.azem-byte.com/avatars/user-11.jpg"
        },
        "rating": 5,
        "title": "Excellent gaming laptop!",
        "content": "This laptop exceeded my expectations. Great performance for gaming and work.",
        "images": [
          "https://cdn.azem-byte.com/reviews/review-200-1.jpg",
          "https://cdn.azem-byte.com/reviews/review-200-2.jpg"
        ],
        "verified_purchase": true,
        "helpful_count": 15,
        "created_at": "2024-01-20T16:45:00Z",
        "updated_at": "2024-01-20T16:45:00Z"
      },
      {
        "id": "review-550e8400-e29b-41d4-a716-446655440201",
        "user": {
          "id": "550e8400-e29b-41d4-a716-446655440012",
          "username": "gamer_pro",
          "avatar": "https://cdn.azem-byte.com/avatars/user-12.jpg"
        },
        "rating": 4,
        "title": "Good but expensive",
        "content": "Great laptop but the price is quite high. Performance is solid though.",
        "images": [],
        "verified_purchase": true,
        "helpful_count": 8,
        "created_at": "2024-01-19T14:20:00Z",
        "updated_at": "2024-01-19T14:20:00Z"
      }
    ],
    "summary": {
      "total_reviews": 156,
      "average_rating": 4.8,
      "rating_distribution": {
        "5": 98,
        "4": 45,
        "3": 10,
        "2": 2,
        "1": 1
      }
    },
    "pagination": {
      "page": 1,
      "limit": 10,
      "total_pages": 16,
      "has_next": true
    }
  }
}
```

#### 1.5.2 Create Product Review

**Request:**

```http
POST /api/reviews/product/550e8400-e29b-41d4-a716-446655440001
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
Content-Type: application/json

{
  "rating": 5,
  "title": "Amazing laptop for developers",
  "content": "I've been using this laptop for 3 months now and it's perfect for my development work. The screen is crisp and the performance is excellent.",
  "order_id": "order-550e8400-e29b-41d4-a716-446655440100"
}
```

**Response:**

```json
{
  "success": true,
  "data": {
    "review": {
      "id": "review-550e8400-e29b-41d4-a716-446655440202",
      "product_id": "550e8400-e29b-41d4-a716-446655440001",
      "user_id": "550e8400-e29b-41d4-a716-446655440010",
      "rating": 5,
      "title": "Amazing laptop for developers",
      "content": "I've been using this laptop for 3 months now and it's perfect for my development work. The screen is crisp and the performance is excellent.",
      "verified_purchase": true,
      "status": "published",
      "created_at": "2024-01-21T15:00:00Z"
    }
  },
  "message": "Review submitted successfully"
}
```

#### 1.5.3 Upload Review Images

**Request:**

```http
POST /api/reviews/review-550e8400-e29b-41d4-a716-446655440202/images
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
Content-Type: multipart/form-data

images: [file1.jpg, file2.jpg]
```

**Response:**

```json
{
  "success": true,
  "data": {
    "review_id": "review-550e8400-e29b-41d4-a716-446655440202",
    "uploaded_images": [
      {
        "id": "img-review-1",
        "url": "https://cdn.azem-byte.com/reviews/review-202-1.jpg",
        "thumbnail": "https://cdn.azem-byte.com/reviews/thumbs/review-202-1.jpg"
      },
      {
        "id": "img-review-2",
        "url": "https://cdn.azem-byte.com/reviews/review-202-2.jpg",
        "thumbnail": "https://cdn.azem-byte.com/reviews/thumbs/review-202-2.jpg"
      }
    ]
  },
  "message": "Images uploaded successfully"
}
```

#### 1.5.4 Mark Review as Helpful

**Request:**

```http
POST /api/reviews/review-550e8400-e29b-41d4-a716-446655440200/helpful
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

**Response:**

```json
{
  "success": true,
  "data": {
    "review_id": "review-550e8400-e29b-41d4-a716-446655440200",
    "helpful_count": 16,
    "user_marked_helpful": true
  },
  "message": "Review marked as helpful"
}
```

### 1.6 Recommendation Service APIs

#### 1.6.1 Get Product Recommendations

**Request:**

```http
GET /api/recommendations/products?type=personalized&limit=12
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

**Response:**

```json
{
  "success": true,
  "data": {
    "type": "personalized",
    "recommendations": [
      {
        "product_id": "550e8400-e29b-41d4-a716-446655440005",
        "name": "Dell XPS 13 Plus",
        "price": 22999000,
        "image": "https://cdn.azem-byte.com/products/dell-xps-13-1.jpg",
        "rating": 4.7,
        "confidence_score": 0.92,
        "reason": "Based on your interest in premium laptops"
      },
      {
        "product_id": "550e8400-e29b-41d4-a716-446655440006",
        "name": "MacBook Air M2",
        "price": 18999000,
        "image": "https://cdn.azem-byte.com/products/macbook-air-m2-1.jpg",
        "rating": 4.9,
        "confidence_score": 0.88,
        "reason": "Popular among users with similar preferences"
      }
    ],
    "metadata": {
      "algorithm": "collaborative_filtering",
      "generated_at": "2024-01-21T15:30:00Z",
      "user_profile_updated": "2024-01-21T12:00:00Z"
    }
  }
}
```

#### 1.6.2 Get Similar Products

**Request:**

```http
GET /api/recommendations/similar/550e8400-e29b-41d4-a716-446655440001?limit=8
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

**Response:**

```json
{
  "success": true,
  "data": {
    "base_product_id": "550e8400-e29b-41d4-a716-446655440001",
    "similar_products": [
      {
        "product_id": "550e8400-e29b-41d4-a716-446655440007",
        "name": "ASUS ROG Strix G15",
        "price": 23999000,
        "image": "https://cdn.azem-byte.com/products/asus-rog-strix-g15-1.jpg",
        "rating": 4.6,
        "similarity_score": 0.95,
        "similar_features": ["Gaming", "AMD Ryzen", "RTX Graphics"]
      },
      {
        "product_id": "550e8400-e29b-41d4-a716-446655440008",
        "name": "MSI Gaming GE66",
        "price": 27999000,
        "image": "https://cdn.azem-byte.com/products/msi-ge66-1.jpg",
        "rating": 4.5,
        "similarity_score": 0.89,
        "similar_features": ["Gaming", "High Performance", "RGB Keyboard"]
      }
    ]
  }
}
```

### 1.7 Notification Service APIs

#### 1.7.1 Get User Notifications

**Request:**

```http
GET /api/notifications?page=1&limit=20&type=all&status=unread
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

**Response:**

```json
{
  "success": true,
  "data": {
    "notifications": [
      {
        "id": "notif-550e8400-e29b-41d4-a716-446655440300",
        "type": "order_shipped",
        "title": "Your order has been shipped!",
        "message": "Order AZB-2024-000001 is on its way. Track your package with JNE123456789",
        "data": {
          "order_id": "order-550e8400-e29b-41d4-a716-446655440100",
          "tracking_number": "JNE123456789"
        },
        "read": false,
        "created_at": "2024-01-22T09:15:00Z"
      },
      {
        "id": "notif-550e8400-e29b-41d4-a716-446655440301",
        "type": "payment_confirmed",
        "title": "Payment confirmed",
        "message": "Your payment for order AZB-2024-000001 has been confirmed",
        "data": {
          "order_id": "order-550e8400-e29b-41d4-a716-446655440100",
          "amount": 33545600
        },
        "read": true,
        "created_at": "2024-01-21T13:05:00Z"
      }
    ],
    "pagination": {
      "page": 1,
      "limit": 20,
      "total_items": 45,
      "total_pages": 3
    },
    "summary": {
      "total_notifications": 45,
      "unread_count": 12
    }
  }
}
```

#### 1.7.2 Mark Notification as Read

**Request:**

```http
PUT /api/notifications/notif-550e8400-e29b-41d4-a716-446655440300/read
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

**Response:**

```json
{
  "success": true,
  "data": {
    "notification_id": "notif-550e8400-e29b-41d4-a716-446655440300",
    "read": true,
    "read_at": "2024-01-22T10:30:00Z"
  },
  "message": "Notification marked as read"
}
```

#### 1.7.3 Get Notification Preferences

**Request:**

```http
GET /api/notifications/preferences
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

**Response:**

```json
{
  "success": true,
  "data": {
    "preferences": {
      "email": {
        "order_updates": true,
        "promotions": false,
        "newsletter": true,
        "security_alerts": true
      },
      "push": {
        "order_updates": true,
        "promotions": false,
        "price_alerts": true,
        "stock_alerts": false
      },
      "sms": {
        "order_updates": true,
        "security_alerts": true,
        "promotions": false
      }
    },
    "updated_at": "2024-01-15T14:20:00Z"
  }
}
```

#### 1.7.4 Update Notification Preferences

**Request:**

```http
PUT /api/notifications/preferences
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
Content-Type: application/json

{
  "email": {
    "order_updates": true,
    "promotions": true,
    "newsletter": false,
    "security_alerts": true
  },
  "push": {
    "order_updates": true,
    "promotions": true,
    "price_alerts": false,
    "stock_alerts": true
  }
}
```

**Response:**

```json
{
  "success": true,
  "data": {
    "preferences": {
      "email": {
        "order_updates": true,
        "promotions": true,
        "newsletter": false,
        "security_alerts": true
      },
      "push": {
        "order_updates": true,
        "promotions": true,
        "price_alerts": false,
        "stock_alerts": true
      },
      "sms": {
        "order_updates": true,
        "security_alerts": true,
        "promotions": false
      }
    },
    "updated_at": "2024-01-21T16:00:00Z"
  },
  "message": "Notification preferences updated successfully"
}
```

### 1.8 Media Service APIs

#### 1.8.1 Upload Image

**Request:**

```http
POST /api/media/upload
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
Content-Type: multipart/form-data

file: [image.jpg]
type: product
category: main
```

**Response:**

```json
{
  "success": true,
  "data": {
    "media": {
      "id": "media-550e8400-e29b-41d4-a716-446655440400",
      "filename": "product-image-123.jpg",
      "original_name": "image.jpg",
      "type": "image",
      "category": "product",
      "size": 2048576,
      "mime_type": "image/jpeg",
      "urls": {
        "original": "https://cdn.azem-byte.com/media/original/product-image-123.jpg",
        "large": "https://cdn.azem-byte.com/media/large/product-image-123.jpg",
        "medium": "https://cdn.azem-byte.com/media/medium/product-image-123.jpg",
        "small": "https://cdn.azem-byte.com/media/small/product-image-123.jpg",
        "thumbnail": "https://cdn.azem-byte.com/media/thumbs/product-image-123.jpg"
      },
      "metadata": {
        "width": 1920,
        "height": 1080,
        "format": "JPEG",
        "color_space": "sRGB"
      },
      "uploaded_at": "2024-01-21T16:30:00Z"
    }
  },
  "message": "Image uploaded successfully"
}
```

#### 1.8.2 Get Media Details

**Request:**

```http
GET /api/media/media-550e8400-e29b-41d4-a716-446655440400
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

**Response:**

```json
{
  "success": true,
  "data": {
    "media": {
      "id": "media-550e8400-e29b-41d4-a716-446655440400",
      "filename": "product-image-123.jpg",
      "original_name": "image.jpg",
      "type": "image",
      "category": "product",
      "size": 2048576,
      "mime_type": "image/jpeg",
      "urls": {
        "original": "https://cdn.azem-byte.com/media/original/product-image-123.jpg",
        "large": "https://cdn.azem-byte.com/media/large/product-image-123.jpg",
        "medium": "https://cdn.azem-byte.com/media/medium/product-image-123.jpg",
        "small": "https://cdn.azem-byte.com/media/small/product-image-123.jpg",
        "thumbnail": "https://cdn.azem-byte.com/media/thumbs/product-image-123.jpg"
      },
      "metadata": {
        "width": 1920,
        "height": 1080,
        "format": "JPEG",
        "color_space": "sRGB",
        "file_hash": "sha256:abc123def456..."
      },
      "usage_count": 3,
      "uploaded_by": "550e8400-e29b-41d4-a716-446655440010",
      "uploaded_at": "2024-01-21T16:30:00Z"
    }
  }
}
```

#### 1.8.3 Delete Media

**Request:**

```http
DELETE /api/media/media-550e8400-e29b-41d4-a716-446655440400
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

**Response:**

```json
{
  "success": true,
  "data": {
    "media_id": "media-550e8400-e29b-41d4-a716-446655440400",
    "deleted_at": "2024-01-21T17:00:00Z",
    "cleanup_status": "scheduled"
  },
  "message": "Media deleted successfully"
}
```

---

## 2. Internal Service-to-Service gRPC APIs

Komunikasi antar layanan di dalam service mesh menggunakan gRPC untuk latensi rendah dan performa tinggi. Komunikasi ini terjadi secara langsung dan diamankan oleh mTLS yang dikelola Istio.

### Konsep Dasar

- **Kontrak API**: Didefinisikan menggunakan file `.proto`.
- **Client & Server**: Kode client dan server stub di-generate secara otomatis dari file `.proto`.
- **Metadata**: Digunakan untuk mengirim informasi lintas permintaan (cross-cutting concerns) seperti ID pelacakan (tracing IDs).
- **Service Discovery**: Menggunakan Kubernetes DNS untuk menemukan service (contoh: `payment-service.default.svc.cluster.local:50051`).

### 2.1 Order Service → Payment Service (Process Payment)

Ini adalah contoh bagaimana `Order Service` akan memanggil `Payment Service` untuk memproses pembayaran setelah pesanan dibuat.

#### 2.1.1 File `.proto` (payment/v1/payment.proto)

```protobuf
syntax = "proto3";

package payment.v1;

import "google/protobuf/timestamp.proto";

option go_package = "github.com/zaidanm16/azem-byte/protos/gen/go/payment/v1;paymentv1";

// PaymentService menangani semua operasi terkait pembayaran.
service PaymentService {
  // ProcessPayment memproses permintaan pembayaran untuk sebuah pesanan.
  rpc ProcessPayment(ProcessPaymentRequest) returns (ProcessPaymentResponse);

  // RefundPayment memproses pengembalian dana untuk sebuah transaksi.
  rpc RefundPayment(RefundPaymentRequest) returns (RefundPaymentResponse);
}

message ProcessPaymentRequest {
  string order_id = 1;         // ID unik dari pesanan
  int64 amount = 2;              // Jumlah yang harus dibayar
  string currency = 3;         // Mata uang (misalnya, "IDR")
  string customer_id = 4;      // ID pengguna yang melakukan pembayaran
  string payment_method_token = 5; // Token metode pembayaran dari klien
}

message ProcessPaymentResponse {
  string payment_id = 1;       // ID unik dari pembayaran
  string status = 2;             // Status pembayaran (misalnya, "pending", "success")
  string redirect_url = 3;       // URL untuk redirect jika diperlukan
  google.protobuf.Timestamp expires_at = 4; // Waktu kedaluwarsa pembayaran
}

message RefundPaymentRequest {
  string original_payment_id = 1;
  int64 amount = 2;
  string reason = 3;
}

message RefundPaymentResponse {
  string refund_id = 1;
  string status = 2;
}
```

#### 2.1.2 Contoh Kode Client (Order Service - Java)

```java
package com.azembyte.order.client;

import io.grpc.ManagedChannel;
import io.grpc.ManagedChannelBuilder;
import io.grpc.Metadata;
import io.grpc.stub.MetadataUtils;
import payment.v1.PaymentServiceGrpc;
import payment.v1.ProcessPaymentRequest;
import payment.v1.ProcessPaymentResponse;

import java.util.concurrent.TimeUnit;

public class PaymentServiceClient {
    private final ManagedChannel channel;
    private final PaymentServiceGrpc.PaymentServiceBlockingStub blockingStub;

    public PaymentServiceClient() {
        // Koneksi ke Payment Service menggunakan DNS internal Kubernetes
        this.channel = ManagedChannelBuilder
            .forAddress("payment-service.default.svc.cluster.local", 50051)
            .usePlaintext() // mTLS dihandle oleh Istio
            .build();
        this.blockingStub = PaymentServiceGrpc.newBlockingStub(channel);
    }

    public ProcessPaymentResponse processPayment(String requestId, String orderId,
                                               long amount, String customerId,
                                               String paymentMethodToken) {
        // Membuat metadata untuk propagasi context
        Metadata metadata = new Metadata();
        metadata.put(Metadata.Key.of("x-request-id", Metadata.ASCII_STRING_MARSHALLER), requestId);
        metadata.put(Metadata.Key.of("x-source-service", Metadata.ASCII_STRING_MARSHALLER), "order-service");

        // Melakukan panggilan gRPC dengan metadata
        ProcessPaymentRequest request = ProcessPaymentRequest.newBuilder()
            .setOrderId(orderId)
            .setAmount(amount)
            .setCurrency("IDR")
            .setCustomerId(customerId)
            .setPaymentMethodToken(paymentMethodToken)
            .build();

        return blockingStub
            .withInterceptors(MetadataUtils.newAttachHeadersInterceptor(metadata))
            .withDeadlineAfter(5, TimeUnit.SECONDS)
            .processPayment(request);
    }

    public void shutdown() throws InterruptedException {
        channel.shutdown().awaitTermination(5, TimeUnit.SECONDS);
    }
}
```

### 2.2 Cart Service → Product Service (Validate Items)

Ini adalah contoh bagaimana `Cart Service` memvalidasi item (harga, stok) dengan `Product Service` sebelum checkout.

#### 2.2.1 File `.proto` (product/v1/product.proto)

```protobuf
syntax = "proto3";

package product.v1;

option go_package = "github.com/zaidanm16/azem-byte/protos/gen/go/product/v1;productv1";

// ProductService untuk validasi dan informasi produk.
service ProductService {
  // ValidateItems memvalidasi daftar item, memeriksa harga dan ketersediaan.
  rpc ValidateItems(ValidateItemsRequest) returns (ValidateItemsResponse);

  // GetProductDetailsBatch mengambil detail untuk sekumpulan produk.
  rpc GetProductDetailsBatch(GetProductDetailsBatchRequest) returns (GetProductDetailsBatchResponse);
}

message ItemToValidate {
  string product_id = 1;
  string variant_id = 2;
  int32 quantity = 3;
}

message ValidateItemsRequest {
  repeated ItemToValidate items = 1;
}

message ValidatedItem {
  string product_id = 1;
  string variant_id = 2;
  bool is_valid = 3;
  int64 current_price = 4;
  string name = 5;
  bool is_available = 6;
  int32 available_stock = 7;
}

message ValidateItemsResponse {
  bool all_items_valid = 1;
  repeated ValidatedItem items = 2;
}

message GetProductDetailsBatchRequest {
  repeated string product_ids = 1;
}

message ProductDetail {
  string id = 1;
  string name = 2;
  int64 price = 3;
  string image_url = 4;
  string category = 5;
  string brand = 6;
}

message GetProductDetailsBatchResponse {
  repeated ProductDetail products = 1;
}
```

#### 2.2.2 Contoh Kode Client (Cart Service - Go)

```go
package client

import (
    "context"
    "log"
    "time"

    "google.golang.org/grpc"
    "google.golang.org/grpc/credentials/insecure"
    "google.golang.org/grpc/metadata"

    productv1 "github.com/zaidanm16/azem-byte/protos/gen/go/product/v1"
)

type ProductServiceClient struct {
    conn   *grpc.ClientConn
    client productv1.ProductServiceClient
}

func NewProductServiceClient() (*ProductServiceClient, error) {
    // Koneksi ke Product Service menggunakan DNS internal Kubernetes
    conn, err := grpc.Dial(
        "product-service.default.svc.cluster.local:50051",
        grpc.WithTransportCredentials(insecure.NewCredentials()),
    )
    if err != nil {
        return nil, err
    }

    client := productv1.NewProductServiceClient(conn)
    return &ProductServiceClient{
        conn:   conn,
        client: client,
    }, nil
}

func (c *ProductServiceClient) ValidateItems(requestID string, items []*productv1.ItemToValidate) (*productv1.ValidateItemsResponse, error) {
    // Membuat konteks dengan timeout dan metadata
    ctx, cancel := context.WithTimeout(context.Background(), 3*time.Second)
    defer cancel()

    // Mempropagasi Request ID dan informasi lainnya melalui metadata
    md := metadata.New(map[string]string{
        "x-request-id":     requestID,
        "x-source-service": "cart-service",
    })
    ctx = metadata.NewOutgoingContext(ctx, md)

    // Melakukan panggilan gRPC
    resp, err := c.client.ValidateItems(ctx, &productv1.ValidateItemsRequest{
        Items: items,
    })

    if err != nil {
        log.Printf("Failed to validate items: %v", err)
        return nil, err
    }

    return resp, nil
}

func (c *ProductServiceClient) Close() error {
    return c.conn.Close()
}
```

### 2.3 Order Service → Inventory Service (Reserve Stock)

Contoh bagaimana `Order Service` mereservasi stok melalui `Inventory Service`.

#### 2.3.1 File `.proto` (inventory/v1/inventory.proto)

```protobuf
syntax = "proto3";

package inventory.v1;

import "google/protobuf/timestamp.proto";

option go_package = "github.com/zaidanm16/azem-byte/protos/gen/go/inventory/v1;inventoryv1";

// InventoryService mengelola stok dan reservasi produk.
service InventoryService {
  // ReserveStock mereservasi stok untuk pesanan.
  rpc ReserveStock(ReserveStockRequest) returns (ReserveStockResponse);

  // ReleaseReservation melepaskan reservasi stok.
  rpc ReleaseReservation(ReleaseReservationRequest) returns (ReleaseReservationResponse);

  // CheckAvailability memeriksa ketersediaan stok.
  rpc CheckAvailability(CheckAvailabilityRequest) returns (CheckAvailabilityResponse);
}

message StockItem {
  string product_id = 1;
  string variant_id = 2;
  int32 quantity = 3;
}

message ReserveStockRequest {
  string order_id = 1;
  repeated StockItem items = 2;
  google.protobuf.Timestamp expires_at = 3;
}

message ReserveStockResponse {
  string reservation_id = 1;
  bool success = 2;
  repeated StockReservationResult results = 3;
}

message StockReservationResult {
  string product_id = 1;
  string variant_id = 2;
  bool reserved = 3;
  int32 reserved_quantity = 4;
  string reason = 5;
}
```

message ReleaseReservationRequest {
string reservation_id = 1;
string reason = 2;
}

message ReleaseReservationResponse {
bool success = 1;
string message = 2;
}

message CheckAvailabilityRequest {
repeated StockItem items = 1;
}

message CheckAvailabilityResponse {
repeated StockAvailabilityResult results = 1;
}

message StockAvailabilityResult {
string product_id = 1;
string variant_id = 2;
bool available = 3;
int32 available_quantity = 4;
}

````

#### 2.3.2 Contoh Kode Client (Order Service - Java)

```java
package com.azembyte.order.client;

import io.grpc.ManagedChannel;
import io.grpc.ManagedChannelBuilder;
import io.grpc.Metadata;
import io.grpc.stub.MetadataUtils;
import inventory.v1.InventoryServiceGrpc;
import inventory.v1.ReserveStockRequest;
import inventory.v1.ReserveStockResponse;
import inventory.v1.StockItem;

import java.util.List;
import java.util.concurrent.TimeUnit;

public class InventoryServiceClient {
    private final ManagedChannel channel;
    private final InventoryServiceGrpc.InventoryServiceBlockingStub blockingStub;

    public InventoryServiceClient() {
        this.channel = ManagedChannelBuilder
            .forAddress("inventory-service.default.svc.cluster.local", 50051)
            .usePlaintext()
            .build();
        this.blockingStub = InventoryServiceGrpc.newBlockingStub(channel);
    }

    public ReserveStockResponse reserveStock(String requestId, String orderId,
                                           List<StockItem> items) {
        Metadata metadata = new Metadata();
        metadata.put(Metadata.Key.of("x-request-id", Metadata.ASCII_STRING_MARSHALLER), requestId);
        metadata.put(Metadata.Key.of("x-source-service", Metadata.ASCII_STRING_MARSHALLER), "order-service");

        ReserveStockRequest request = ReserveStockRequest.newBuilder()
            .setOrderId(orderId)
            .addAllItems(items)
            .build();

        return blockingStub
            .withInterceptors(MetadataUtils.newAttachHeadersInterceptor(metadata))
            .withDeadlineAfter(3, TimeUnit.SECONDS)
            .reserveStock(request);
    }

    public void shutdown() throws InterruptedException {
        channel.shutdown().awaitTermination(5, TimeUnit.SECONDS);
    }
}
````

### 2.4 User Service → Cart Service (Merge Carts)

Contoh bagaimana `User Service` memanggil `Cart Service` untuk menggabungkan keranjang guest dengan keranjang user setelah login.

#### 2.4.1 File `.proto` (cart/v1/cart.proto)

```protobuf
syntax = "proto3";

package cart.v1;

option go_package = "github.com/zaidanm16/azem-byte/protos/gen/go/cart/v1;cartv1";

// CartService menyediakan fungsionalitas keranjang internal.
service CartService {
  // GetCartContents mengambil item dari keranjang untuk proses checkout.
  rpc GetCartContents(GetCartContentsRequest) returns (GetCartContentsResponse);

  // MergeCarts menggabungkan keranjang tamu dengan keranjang pengguna setelah login.
  rpc MergeCarts(MergeCartsRequest) returns (MergeCartsResponse);
}

message CartItem {
  string product_id = 1;
  string variant_id = 2;
  int32 quantity = 3;
  int64 price_per_unit = 4;
}

message GetCartContentsRequest {
  string user_id = 1;
}

message GetCartContentsResponse {
  string cart_id = 1;
  string user_id = 2;
  repeated CartItem items = 3;
  int64 total_amount = 4;
}

message MergeCartsRequest {
  string user_id = 1;
  string guest_session_id = 2;
}

message MergeCartsResponse {
  bool success = 1;
  int32 merged_items_count = 2;
  string message = 3;
}
```

#### 2.4.2 Contoh Kode Client (User Service - Node.js)

```javascript
const grpc = require("@grpc/grpc-js");
const protoLoader = require("@grpc/proto-loader");

const CART_PROTO_PATH = "./protos/cart/v1/cart.proto";
const packageDefinition = protoLoader.loadSync(CART_PROTO_PATH);
const cart_proto = grpc.loadPackageDefinition(packageDefinition).cart.v1;

class CartServiceClient {
  constructor() {
    this.client = new cart_proto.CartService(
      "cart-service.default.svc.cluster.local:50051",
      grpc.credentials.createInsecure()
    );
  }

  mergeCarts(requestID, userId, guestSessionId) {
    return new Promise((resolve, reject) => {
      const metadata = new grpc.Metadata();
      metadata.add("x-request-id", requestID);
      metadata.add("x-source-service", "user-service");

      const deadline = new Date();
      deadline.setSeconds(deadline.getSeconds() + 3);

      this.client.mergeCarts(
        {
          user_id: userId,
          guest_session_id: guestSessionId,
        },
        metadata,
        { deadline },
        (error, response) => {
          if (error) {
            console.error("Error merging carts:", error.details);
            reject(error);
            return;
          }
          console.log("Cart merge successful:", response.success);
          console.log("Merged items count:", response.merged_items_count);
          resolve(response);
        }
      );
    });
  }
}

module.exports = CartServiceClient;
```

### 2.5 Order Service → User Service (Get User Profile)

Contoh bagaimana `Order Service` mengambil informasi pengguna dari `User Service`.

#### 2.5.1 File `.proto` (user/v1/user.proto)

```protobuf
syntax = "proto3";

package user.v1;

option go_package = "github.com/zaidanm16/azem-byte/protos/gen/go/user/v1;userv1";

// UserService menyediakan data pengguna internal.
service UserService {
  // GetUserProfile mengambil detail dasar profil pengguna.
  rpc GetUserProfile(GetUserProfileRequest) returns (GetUserProfileResponse);

  // GetUserAddress mengambil alamat pengiriman pengguna.
  rpc GetUserAddress(GetUserAddressRequest) returns (GetUserAddressResponse);

  // ValidateAccessToken digunakan untuk validasi token internal jika diperlukan.
  rpc ValidateAccessToken(ValidateAccessTokenRequest) returns (ValidateAccessTokenResponse);
}

message GetUserProfileRequest {
  string user_id = 1;
}

message GetUserProfileResponse {
  string user_id = 1;
  string username = 2;
  string email = 3;
  string full_name = 4;
  string phone = 5;
}

message Address {
  string id = 1;
  string label = 2;
  string recipient_name = 3;
  string phone = 4;
  string address_line = 5;
  string city = 6;
  string postal_code = 7;
  bool is_default = 8;
}

message GetUserAddressRequest {
  string user_id = 1;
  string address_id = 2; // Jika kosong, kembalikan alamat default
}

message GetUserAddressResponse {
  Address address = 1;
}

message ValidateAccessTokenRequest {
  string access_token = 1;
}

message ValidateAccessTokenResponse {
  bool is_valid = 1;
  string user_id = 2;
  string role = 3;
}
```

#### 2.5.2 Contoh Kode Client (Order Service - Java)

```java
package com.azembyte.order.client;

import io.grpc.ManagedChannel;
import io.grpc.ManagedChannelBuilder;
import io.grpc.Metadata;
import io.grpc.stub.MetadataUtils;
import user.v1.UserServiceGrpc;
import user.v1.GetUserProfileRequest;
import user.v1.GetUserProfileResponse;
import user.v1.GetUserAddressRequest;
import user.v1.GetUserAddressResponse;

import java.util.concurrent.TimeUnit;

public class UserServiceClient {
    private final ManagedChannel channel;
    private final UserServiceGrpc.UserServiceBlockingStub blockingStub;

    public UserServiceClient() {
        this.channel = ManagedChannelBuilder
            .forAddress("user-service.default.svc.cluster.local", 50051)
            .usePlaintext()
            .build();
        this.blockingStub = UserServiceGrpc.newBlockingStub(channel);
    }

    public GetUserProfileResponse getUserProfile(String requestId, String userId) {
        Metadata metadata = new Metadata();
        metadata.put(Metadata.Key.of("x-request-id", Metadata.ASCII_STRING_MARSHALLER), requestId);
        metadata.put(Metadata.Key.of("x-source-service", Metadata.ASCII_STRING_MARSHALLER), "order-service");

        GetUserProfileRequest request = GetUserProfileRequest.newBuilder()
            .setUserId(userId)
            .build();

        return blockingStub
            .withInterceptors(MetadataUtils.newAttachHeadersInterceptor(metadata))
            .withDeadlineAfter(2, TimeUnit.SECONDS)
            .getUserProfile(request);
    }

    public GetUserAddressResponse getUserAddress(String requestId, String userId, String addressId) {
        Metadata metadata = new Metadata();
        metadata.put(Metadata.Key.of("x-request-id", Metadata.ASCII_STRING_MARSHALLER), requestId);
        metadata.put(Metadata.Key.of("x-source-service", Metadata.ASCII_STRING_MARSHALLER), "order-service");

        GetUserAddressRequest request = GetUserAddressRequest.newBuilder()
            .setUserId(userId)
            .setAddressId(addressId)
            .build();

        return blockingStub
            .withInterceptors(MetadataUtils.newAttachHeadersInterceptor(metadata))
            .withDeadlineAfter(2, TimeUnit.SECONDS)
            .getUserAddress(request);
    }

    public void shutdown() throws InterruptedException {
        channel.shutdown().awaitTermination(5, TimeUnit.SECONDS);
    }
}
```

### 2.6 Order Service → Notification Service (Send Notification)

Contoh bagaimana `Order Service` mengirim notifikasi melalui `Notification Service`.

#### 2.6.1 File `.proto` (notification/v1/notification.proto)

```protobuf
syntax = "proto3";

package notification.v1;

import "google/protobuf/struct.proto";

option go_package = "github.com/zaidanm16/azem-byte/protos/gen/go/notification/v1;notificationv1";

// NotificationService menangani pengiriman notifikasi.
service NotificationService {
  // SendNotification mengirim notifikasi kepada pengguna.
  rpc SendNotification(SendNotificationRequest) returns (SendNotificationResponse);

  // SendBulkNotification mengirim notifikasi ke banyak pengguna.
  rpc SendBulkNotification(SendBulkNotificationRequest) returns (SendBulkNotificationResponse);
}

message SendNotificationRequest {
  string user_id = 1;
  string type = 2; // "order_created", "order_shipped", "payment_confirmed", etc.
  string title = 3;
  string message = 4;
  repeated string channels = 5; // ["email", "push", "sms"]
  google.protobuf.Struct data = 6; // Additional data for the notification
  int32 priority = 7; // 1=low, 2=normal, 3=high, 4=urgent
}

message SendNotificationResponse {
  string notification_id = 1;
  bool success = 2;
  string message = 3;
  repeated ChannelResult channel_results = 4;
}

message ChannelResult {
  string channel = 1;
  bool success = 2;
  string message = 3;
}

message SendBulkNotificationRequest {
  repeated string user_ids = 1;
  string type = 2;
  string title = 3;
  string message = 4;
  repeated string channels = 5;
  google.protobuf.Struct data = 6;
  int32 priority = 7;
}

message SendBulkNotificationResponse {
  string bulk_notification_id = 1;
  bool success = 2;
  int32 total_recipients = 3;
  int32 successful_sends = 4;
  int32 failed_sends = 5;
}
```

#### 2.6.2 Contoh Kode Client (Order Service - Java)

```java
package com.azembyte.order.client;

import io.grpc.ManagedChannel;
import io.grpc.ManagedChannelBuilder;
import io.grpc.Metadata;
import io.grpc.stub.MetadataUtils;
import notification.v1.NotificationServiceGrpc;
import notification.v1.SendNotificationRequest;
import notification.v1.SendNotificationResponse;
import com.google.protobuf.Struct;
import com.google.protobuf.Value;

import java.util.Arrays;
import java.util.concurrent.TimeUnit;

public class NotificationServiceClient {
    private final ManagedChannel channel;
    private final NotificationServiceGrpc.NotificationServiceBlockingStub blockingStub;

    public NotificationServiceClient() {
        this.channel = ManagedChannelBuilder
            .forAddress("notification-service.default.svc.cluster.local", 50051)
            .usePlaintext()
            .build();
        this.blockingStub = NotificationServiceGrpc.newBlockingStub(channel);
    }

    public SendNotificationResponse sendOrderCreatedNotification(String requestId,
                                                               String userId,
                                                               String orderId,
                                                               String orderNumber) {
        Metadata metadata = new Metadata();
        metadata.put(Metadata.Key.of("x-request-id", Metadata.ASCII_STRING_MARSHALLER), requestId);
        metadata.put(Metadata.Key.of("x-source-service", Metadata.ASCII_STRING_MARSHALLER), "order-service");

        // Membuat data tambahan untuk notifikasi
        Struct.Builder dataBuilder = Struct.newBuilder();
        dataBuilder.putFields("order_id", Value.newBuilder().setStringValue(orderId).build());
        dataBuilder.putFields("order_number", Value.newBuilder().setStringValue(orderNumber).build());

        SendNotificationRequest request = SendNotificationRequest.newBuilder()
            .setUserId(userId)
            .setType("order_created")
            .setTitle("Order Created Successfully")
            .setMessage("Your order " + orderNumber + " has been created and is being processed.")
            .addAllChannels(Arrays.asList("email", "push"))
            .setData(dataBuilder.build())
            .setPriority(2) // normal priority
            .build();

        return blockingStub
            .withInterceptors(MetadataUtils.newAttachHeadersInterceptor(metadata))
            .withDeadlineAfter(5, TimeUnit.SECONDS)
            .sendNotification(request);
    }

    public void shutdown() throws InterruptedException {
        channel.shutdown().awaitTermination(5, TimeUnit.SECONDS);
    }
}
```

### 2.7 Review Service → Product Service (Update Rating)

Contoh bagaimana `Review Service` memperbarui rating produk di `Product Service`.

#### 2.7.1 File `.proto` (review/v1/review.proto)

```protobuf
syntax = "proto3";

package review.v1;

option go_package = "github.com/zaidanm16/azem-byte/protos/gen/go/review/v1;reviewv1";

// ReviewService mengelola review dan rating produk.
service ReviewService {
  // GetProductRating mengambil rating rata-rata produk.
  rpc GetProductRating(GetProductRatingRequest) returns (GetProductRatingResponse);

  // GetReviewSummary mengambil ringkasan review untuk produk.
  rpc GetReviewSummary(GetReviewSummaryRequest) returns (GetReviewSummaryResponse);
}

message GetProductRatingRequest {
  string product_id = 1;
}

message GetProductRatingResponse {
  string product_id = 1;
  double average_rating = 2;
  int32 total_reviews = 3;
  RatingDistribution distribution = 4;
}

message RatingDistribution {
  int32 five_star = 1;
  int32 four_star = 2;
  int32 three_star = 3;
  int32 two_star = 4;
  int32 one_star = 5;
}

message GetReviewSummaryRequest {
  string product_id = 1;
  int32 limit = 2;
}

message ReviewSummary {
  string id = 1;
  string user_id = 2;
  string username = 3;
  int32 rating = 4;
  string title = 5;
  string content = 6;
  bool verified_purchase = 7;
  string created_at = 8;
}

message GetReviewSummaryResponse {
  string product_id = 1;
  repeated ReviewSummary reviews = 2;
  double average_rating = 3;
  int32 total_reviews = 4;
}
```

#### 2.7.2 Contoh Kode Client (Product Service - Python)

```python
import grpc
from review.v1 import review_pb2
from review.v1 import review_pb2_grpc
import logging

class ReviewServiceClient:
    def __init__(self):
        # Koneksi ke Review Service menggunakan DNS internal Kubernetes
        self.channel = grpc.insecure_channel(
            'review-service.default.svc.cluster.local:50051'
        )
        self.stub = review_pb2_grpc.ReviewServiceStub(self.channel)

    def get_product_rating(self, request_id: str, product_id: str):
        # Membuat metadata untuk propagasi context
        metadata = [
            ('x-request-id', request_id),
            ('x-source-service', 'product-service'),
        ]

        try:
            request = review_pb2.GetProductRatingRequest(
                product_id=product_id
            )

            response = self.stub.GetProductRating(
                request,
                metadata=metadata,
                timeout=3.0
            )

            logging.info(f"Retrieved rating for product {product_id}: {response.average_rating}")
            return response

        except grpc.RpcError as e:
            logging.error(f"Failed to get product rating: {e.details()}")
            raise

    def get_review_summary(self, request_id: str, product_id: str, limit: int = 5):
        metadata = [
            ('x-request-id', request_id),
            ('x-source-service', 'product-service'),
        ]

        try:
            request = review_pb2.GetReviewSummaryRequest(
                product_id=product_id,
                limit=limit
            )

            response = self.stub.GetReviewSummary(
                request,
                metadata=metadata,
                timeout=3.0
            )

            return response

        except grpc.RpcError as e:
            logging.error(f"Failed to get review summary: {e.details()}")
            raise

    def close(self):
        self.channel.close()
```

### 2.8 Recommendation Service → User Service (Get User Preferences)

Contoh bagaimana `Recommendation Service` mengambil preferensi pengguna dari `User Service`.

#### 2.8.1 File `.proto` (recommendation/v1/recommendation.proto)

```protobuf
syntax = "proto3";

package recommendation.v1;

option go_package = "github.com/zaidanm16/azem-byte/protos/gen/go/recommendation/v1;recommendationv1";

// RecommendationService menyediakan rekomendasi produk.
service RecommendationService {
  // GetPersonalizedRecommendations mengambil rekomendasi personal untuk pengguna.
  rpc GetPersonalizedRecommendations(GetPersonalizedRecommendationsRequest) returns (GetPersonalizedRecommendationsResponse);

  // GetSimilarProducts mengambil produk yang mirip dengan produk tertentu.
  rpc GetSimilarProducts(GetSimilarProductsRequest) returns (GetSimilarProductsResponse);
}

message GetPersonalizedRecommendationsRequest {
  string user_id = 1;
  int32 limit = 2;
  string context = 3; // "homepage", "cart", "product_detail", etc.
}

message ProductRecommendation {
  string product_id = 1;
  string name = 2;
  int64 price = 3;
  string image_url = 4;
  double confidence_score = 5;
  string reason = 6;
}

message GetPersonalizedRecommendationsResponse {
  string user_id = 1;
  repeated ProductRecommendation recommendations = 2;
  string algorithm_used = 3;
  string generated_at = 4;
}

message GetSimilarProductsRequest {
  string product_id = 1;
  int32 limit = 2;
}

message GetSimilarProductsResponse {
  string base_product_id = 1;
  repeated ProductRecommendation similar_products = 2;
}
```

#### 2.8.2 Contoh Kode Client (Frontend Service - Node.js)

```javascript
const grpc = require("@grpc/grpc-js");
const protoLoader = require("@grpc/proto-loader");

const RECOMMENDATION_PROTO_PATH =
  "./protos/recommendation/v1/recommendation.proto";
const packageDefinition = protoLoader.loadSync(RECOMMENDATION_PROTO_PATH);
const recommendation_proto =
  grpc.loadPackageDefinition(packageDefinition).recommendation.v1;

class RecommendationServiceClient {
  constructor() {
    this.client = new recommendation_proto.RecommendationService(
      "recommendation-service.default.svc.cluster.local:50051",
      grpc.credentials.createInsecure()
    );
  }

  async getPersonalizedRecommendations(
    requestID,
    userId,
    limit = 12,
    context = "homepage"
  ) {
    return new Promise((resolve, reject) => {
      const metadata = new grpc.Metadata();
      metadata.add("x-request-id", requestID);
      metadata.add("x-source-service", "frontend-service");

      const deadline = new Date();
      deadline.setSeconds(deadline.getSeconds() + 5);

      this.client.getPersonalizedRecommendations(
        {
          user_id: userId,
          limit: limit,
          context: context,
        },
        metadata,
        { deadline },
        (error, response) => {
          if (error) {
            console.error("Error getting recommendations:", error.details);
            reject(error);
            return;
          }

          console.log(
            `Retrieved ${response.recommendations.length} recommendations for user ${userId}`
          );
          console.log(`Algorithm used: ${response.algorithm_used}`);
          resolve(response);
        }
      );
    });
  }

  async getSimilarProducts(requestID, productId, limit = 8) {
    return new Promise((resolve, reject) => {
      const metadata = new grpc.Metadata();
      metadata.add("x-request-id", requestID);
      metadata.add("x-source-service", "frontend-service");

      const deadline = new Date();
      deadline.setSeconds(deadline.getSeconds() + 3);

      this.client.getSimilarProducts(
        {
          product_id: productId,
          limit: limit,
        },
        metadata,
        { deadline },
        (error, response) => {
          if (error) {
            console.error("Error getting similar products:", error.details);
            reject(error);
            return;
          }

          console.log(
            `Retrieved ${response.similar_products.length} similar products for ${productId}`
          );
          resolve(response);
        }
      );
    });
  }
}

module.exports = RecommendationServiceClient;
```

### 2.9 Media Service → Product Service (Associate Media)

Contoh bagaimana `Media Service` mengasosiasikan media dengan produk di `Product Service`.

#### 2.9.1 File `.proto` (media/v1/media.proto)

```protobuf
syntax = "proto3";

package media.v1;

option go_package = "github.com/zaidanm16/azem-byte/protos/gen/go/media/v1;mediav1";

// MediaService mengelola file media (gambar, video, dokumen).
service MediaService {
  // GetMediaDetails mengambil detail media berdasarkan ID.
  rpc GetMediaDetails(GetMediaDetailsRequest) returns (GetMediaDetailsResponse);

  // GetMediaBatch mengambil detail beberapa media sekaligus.
  rpc GetMediaBatch(GetMediaBatchRequest) returns (GetMediaBatchResponse);
}

message GetMediaDetailsRequest {
  string media_id = 1;
}

message MediaDetails {
  string id = 1;
  string filename = 2;
  string original_name = 3;
  string type = 4; // "image", "video", "document"
  string category = 5; // "product", "review", "avatar", etc.
  int64 size = 6;
  string mime_type = 7;
  MediaUrls urls = 8;
  MediaMetadata metadata = 9;
  string uploaded_at = 10;
}

message MediaUrls {
  string original = 1;
  string large = 2;
  string medium = 3;
  string small = 4;
  string thumbnail = 5;
}

message MediaMetadata {
  int32 width = 1;
  int32 height = 2;
  string format = 3;
  string color_space = 4;
  string file_hash = 5;
}

message GetMediaDetailsResponse {
  MediaDetails media = 1;
}

message GetMediaBatchRequest {
  repeated string media_ids = 1;
}

message GetMediaBatchResponse {
  repeated MediaDetails media_list = 1;
}
```

#### 2.9.2 Contoh Kode Client (Product Service - Python)

```python
import grpc
from media.v1 import media_pb2
from media.v1 import media_pb2_grpc
import logging
from typing import List

class MediaServiceClient:
    def __init__(self):
        self.channel = grpc.insecure_channel(
            'media-service.default.svc.cluster.local:50051'
        )
        self.stub = media_pb2_grpc.MediaServiceStub(self.channel)

    def get_media_details(self, request_id: str, media_id: str):
        metadata = [
            ('x-request-id', request_id),
            ('x-source-service', 'product-service'),
        ]

        try:
            request = media_pb2.GetMediaDetailsRequest(
                media_id=media_id
            )

            response = self.stub.GetMediaDetails(
                request,
                metadata=metadata,
                timeout=2.0
            )

            logging.info(f"Retrieved media details for {media_id}")
            return response.media

        except grpc.RpcError as e:
            logging.error(f"Failed to get media details: {e.details()}")
            raise

    def get_media_batch(self, request_id: str, media_ids: List[str]):
        metadata = [
            ('x-request-id', request_id),
            ('x-source-service', 'product-service'),
        ]

        try:
            request = media_pb2.GetMediaBatchRequest(
                media_ids=media_ids
            )

            response = self.stub.GetMediaBatch(
                request,
                metadata=metadata,
                timeout=3.0
            )

            logging.info(f"Retrieved {len(response.media_list)} media details")
            return response.media_list

        except grpc.RpcError as e:
            logging.error(f"Failed to get media batch: {e.details()}")
            raise

    def close(self):
        self.channel.close()
```

---

## 3. Best Practices untuk gRPC Communication

### 3.1 Error Handling

Semua gRPC client harus menangani error dengan baik:

```go
// Go example
resp, err := client.ProcessPayment(ctx, request)
if err != nil {
    if status, ok := status.FromError(err); ok {
        switch status.Code() {
        case codes.DeadlineExceeded:
            log.Error("Payment service timeout")
        case codes.Unavailable:
            log.Error("Payment service unavailable")
        case codes.InvalidArgument:
            log.Error("Invalid payment request")
        default:
            log.Errorf("Payment failed: %v", status.Message())
        }
    }
    return err
}
```

### 3.2 Timeout & Retry Configuration

```java
// Java example
private static final RetryPolicy RETRY_POLICY = RetryPolicy.newBuilder()
    .setMaxAttempts(3)
    .setInitialBackoff(Duration.ofMillis(100))
    .setMaxBackoff(Duration.ofSeconds(1))
    .setBackoffMultiplier(2.0)
    .setRetryableStatusCodes(Status.Code.UNAVAILABLE, Status.Code.DEADLINE_EXCEEDED)
    .build();

public ProcessPaymentResponse processPaymentWithRetry(ProcessPaymentRequest request) {
    return blockingStub
        .withOption(RETRY_POLICY, RETRY_POLICY)
        .withDeadlineAfter(5, TimeUnit.SECONDS)
        .processPayment(request);
}
```

### 3.3 Metadata Propagation

```python
# Python example
def create_metadata(request_id: str, source_service: str):
    return [
        ('x-request-id', request_id),
        ('x-source-service', source_service),
        ('x-user-id', get_current_user_id()),
        ('x-correlation-id', get_correlation_id()),
    ]
```

### 3.4 Health Checks

Setiap gRPC service harus mengimplementasikan health check:

```protobuf
// health/v1/health.proto
syntax = "proto3";

package grpc.health.v1;

service Health {
  rpc Check(HealthCheckRequest) returns (HealthCheckResponse
```

);
}

message HealthCheckRequest {
string service = 1;
}

message HealthCheckResponse {
enum ServingStatus {
UNKNOWN = 0;
SERVING = 1;
NOT_SERVING = 2;
SERVICE_UNKNOWN = 3;
}
ServingStatus status = 1;
}

````

---

## 4. Service Integration Patterns

### 4.1 Synchronous Communication Flow

```mermaid
sequenceDiagram
    participant Client
    participant Kong
    participant OrderService
    participant PaymentService
    participant InventoryService
    participant NotificationService

    Client->>Kong: POST /api/orders/create
    Kong->>OrderService: HTTP Request (with JWT)

    OrderService->>InventoryService: ReserveStock (gRPC)
    InventoryService-->>OrderService: ReservationResponse

    OrderService->>PaymentService: ProcessPayment (gRPC)
    PaymentService-->>OrderService: PaymentResponse

    OrderService->>NotificationService: SendNotification (gRPC)
    NotificationService-->>OrderService: NotificationResponse

    OrderService-->>Kong: HTTP Response
    Kong-->>Client: Order Created Response
````

### 4.2 Error Handling & Compensation

```mermaid
sequenceDiagram
    participant OrderService
    participant PaymentService
    participant InventoryService

    OrderService->>InventoryService: ReserveStock
    InventoryService-->>OrderService: Success

    OrderService->>PaymentService: ProcessPayment
    PaymentService-->>OrderService: Failed

    Note over OrderService: Compensation Required
    OrderService->>InventoryService: ReleaseReservation
    InventoryService-->>OrderService: Released

    OrderService-->>Client: Order Failed Response
```

### 4.3 Request ID Propagation

Setiap request yang masuk melalui Kong Gateway akan mendapatkan unique request ID yang dipropagasi ke semua service calls:

```
Kong Gateway (Generate x-request-id)
    ↓
Order Service (Propagate via gRPC metadata)
    ↓
Payment Service (Log with same request ID)
    ↓
Inventory Service (Log with same request ID)
```

---

## 5. Performance Considerations

### 5.1 Istio-Managed Connection Pooling

Connection pooling untuk gRPC communication dikelola secara otomatis oleh Istio service mesh melalui konfigurasi DestinationRule:

```yaml
# Istio DestinationRule untuk connection pooling
apiVersion: networking.istio.io/v1beta1
kind: DestinationRule
metadata:
  name: payment-service-destination
  namespace: default
spec:
  host: payment-service.default.svc.cluster.local
  trafficPolicy:
    connectionPool:
      tcp:
        maxConnections: 10
        connectTimeout: 30s
        keepAlive:
          time: 7200s
          interval: 75s
      http:
        http1MaxPendingRequests: 10
        http2MaxRequests: 100
        maxRequestsPerConnection: 2
        maxRetries: 3
        consecutiveGatewayErrors: 5
        interval: 30s
        baseEjectionTime: 30s
```

### 5.2 Istio-Managed Circuit Breaker

Circuit breaker pattern diimplementasikan melalui Istio tanpa perlu kode aplikasi tambahan:

```yaml
# Istio DestinationRule untuk circuit breaker
apiVersion: networking.istio.io/v1beta1
kind: DestinationRule
metadata:
  name: payment-service-circuit-breaker
  namespace: default
spec:
  host: payment-service.default.svc.cluster.local
  trafficPolicy:
    outlierDetection:
      consecutiveGatewayErrors: 3
      consecutive5xxErrors: 3
      interval: 30s
      baseEjectionTime: 30s
      maxEjectionPercent: 50
      minHealthPercent: 30
    connectionPool:
      tcp:
        maxConnections: 10
      http:
        http1MaxPendingRequests: 10
        maxRequestsPerConnection: 2
```

Dengan konfigurasi ini, aplikasi hanya perlu membuat gRPC client sederhana:

```go
// Go example - Simple gRPC client (Istio handles pooling & circuit breaking)
func createGRPCConnection(address string) (*grpc.ClientConn, error) {
    return grpc.Dial(address,
        grpc.WithTransportCredentials(insecure.NewCredentials()), // mTLS handled by Istio
    )
}
```

```java
// Java example - Simple gRPC client
public class PaymentServiceClient {
    private final ManagedChannel channel;
    private final PaymentServiceGrpc.PaymentServiceBlockingStub blockingStub;

    public PaymentServiceClient() {
        // Istio handles connection pooling and circuit breaking
        this.channel = ManagedChannelBuilder
            .forAddress("payment-service.default.svc.cluster.local", 50051)
            .usePlaintext() // mTLS handled by Istio
            .build();
        this.blockingStub = PaymentServiceGrpc.newBlockingStub(channel);
    }
}
```

### 5.3 Caching Strategies

```python
# Python example with Redis caching
import redis
import json
from functools import wraps

redis_client = redis.Redis(host='redis-service', port=6379, db=0)

def cache_grpc_response(expiry=300):
    def decorator(func):
        @wraps(func)
        def wrapper(*args, **kwargs):
            # Create cache key from function name and arguments
            cache_key = f"{func.__name__}:{hash(str(args) + str(kwargs))}"

            # Try to get from cache
            cached_result = redis_client.get(cache_key)
            if cached_result:
                return json.loads(cached_result)

            # Call the actual function
            result = func(*args, **kwargs)

            # Cache the result
            redis_client.setex(cache_key, expiry, json.dumps(result))

            return result
        return wrapper
    return decorator

@cache_grpc_response(expiry=600)
def get_product_details(product_id):
    # gRPC call to product service
    pass
```

---

## 6. Monitoring & Observability

### 6.1 Distributed Tracing

Semua gRPC calls secara otomatis akan di-trace oleh OpenTelemetry dengan W3C Trace Context propagation:

```
Trace ID: 4bf92f3577b34da6a3ce929d0e0e4736
├─ Span: kong.request (Kong Gateway)
├─ Span: order.create (Order Service)
│  ├─ Span: inventory.reserve_stock (Inventory Service)
│  ├─ Span: payment.process (Payment Service)
│  └─ Span: notification.send (Notification Service)
```

### 6.2 Metrics Collection

```go
// Go example - Custom metrics
var (
    grpcRequestsTotal = prometheus.NewCounterVec(
        prometheus.CounterOpts{
            Name: "grpc_requests_total",
            Help: "Total number of gRPC requests",
        },
        []string{"service", "method", "status"},
    )

    grpcRequestDuration = prometheus.NewHistogramVec(
        prometheus.HistogramOpts{
            Name: "grpc_request_duration_seconds",
            Help: "Duration of gRPC requests",
        },
        []string{"service", "method"},
    )
)
```

### 6.3 Health Check Implementation

```python
# Python example - gRPC health check
from grpc_health.v1 import health_pb2
from grpc_health.v1 import health_pb2_grpc

class HealthServicer(health_pb2_grpc.HealthServicer):
    def Check(self, request, context):
        # Check service dependencies
        if self.check_database_connection() and self.check_external_services():
            return health_pb2.HealthCheckResponse(
                status=health_pb2.HealthCheckResponse.SERVING
            )
        else:
            return health_pb2.HealthCheckResponse(
                status=health_pb2.HealthCheckResponse.NOT_SERVING
            )
```

---

## 7. Security Considerations

### 7.1 mTLS Configuration

Semua komunikasi gRPC internal diamankan dengan mTLS yang dikelola oleh Istio:

```yaml
# Istio PeerAuthentication
apiVersion: security.istio.io/v1beta1
kind: PeerAuthentication
metadata:
  name: default
  namespace: default
spec:
  mtls:
    mode: STRICT
```

### 7.2 Service Authorization

```yaml
# Istio AuthorizationPolicy
apiVersion: security.istio.io/v1beta1
kind: AuthorizationPolicy
metadata:
  name: payment-service-authz
  namespace: default
spec:
  selector:
    matchLabels:
      app: payment-service
  rules:
    - from:
        - source:
            principals: ["cluster.local/ns/default/sa/order-service"]
    - to:
        - operation:
            methods: ["ProcessPayment", "RefundPayment"]
```

---

## 8. Development Guidelines

### 8.1 Proto File Organization

```
protos/
├── common/
│   ├── v1/
│   │   ├── common.proto
│   │   └── pagination.proto
├── user/
│   └── v1/
│       └── user.proto
├── product/
│   └── v1/
│       └── product.proto
├── cart/
│   └── v1/
│       └── cart.proto
└── order/
    └── v1/
        └── order.proto
```

### 8.2 API Versioning

```protobuf
// Versioning example
syntax = "proto3";

package product.v2;  // New version

option go_package = "github.com/zaidanm16/azem-byte/protos/gen/go/product/v2;productv2";

// Backward compatible changes
service ProductService {
  rpc ValidateItems(ValidateItemsRequest) returns (ValidateItemsResponse);
  rpc GetProductDetailsBatch(GetProductDetailsBatchRequest) returns (GetProductDetailsBatchResponse);

  // New method in v2
  rpc GetProductRecommendations(GetProductRecommendationsRequest) returns (GetProductRecommendationsResponse);
}
```

### 8.3 Testing Strategies

```go
// Go example - gRPC testing
func TestPaymentServiceClient(t *testing.T) {
    // Setup mock server
    lis := bufconn.Listen(1024 * 1024)
    s := grpc.NewServer()

    mockPaymentService := &MockPaymentService{}
    paymentv1.RegisterPaymentServiceServer(s, mockPaymentService)

    go func() {
        if err := s.Serve(lis); err != nil {
            log.Fatalf("Server exited with error: %v", err)
        }
    }()

    // Create client
    conn, err := grpc.DialContext(context.Background(), "bufnet",
        grpc.WithContextDialer(func(context.Context, string) (net.Conn, error) {
            return lis.Dial()
        }),
        grpc.WithTransportCredentials(insecure.NewCredentials()))

    require.NoError(t, err)
    defer conn.Close()

    client := paymentv1.NewPaymentServiceClient(conn)

    // Test the client
    resp, err := client.ProcessPayment(context.Background(), &paymentv1.ProcessPaymentRequest{
        OrderId:    "test-order-123",
        Amount:     100000,
        Currency:   "IDR",
        CustomerId: "test-user-456",
    })

    assert.NoError(t, err)
    assert.Equal(t, "pending", resp.Status)
}
```

---

## Kesimpulan

Dokumen ini menyediakan contoh lengkap untuk semua API endpoints dalam arsitektur Azem-Byte, baik untuk komunikasi eksternal melalui HTTP/REST maupun komunikasi internal melalui gRPC.

### Ringkasan Arsitektur:

1. **External APIs (HTTP/REST)**: 8 service dengan total 25+ endpoints untuk klien eksternal
2. **Internal APIs (gRPC)**: 9 service interactions dengan 15+ RPC methods untuk komunikasi antar service
3. **Security**: JWT untuk external, mTLS untuk internal
4. **Observability**: Distributed tracing, metrics, dan health checks
5. **Performance**: Connection pooling, circuit breakers, dan caching strategies

Semua contoh dalam dokumen ini mengikuti best practices untuk microservices communication dan siap untuk implementasi production.
