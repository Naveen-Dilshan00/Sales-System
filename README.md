# Advanced Sales Management System with Business Intelligence

A comprehensive full-stack sales management system featuring advanced business intelligence analytics, built with Next.js, Node.js, and Microsoft SQL Server.

## 🚀 Features

- **Multi-role Authentication**: Support for Agents, Sales Representatives, and Suppliers
- **Real-time Inventory Management**: Track stock levels with automated restocking alerts
- **Order Processing**: Complete order lifecycle management
- **Interactive Dashboards**: Role-based dashboards with KPI metrics
- **Sales Forecasting**: Time series analysis using exponential smoothing algorithms
- **Market Basket Analysis**: Association rule mining for cross-selling opportunities
- **Customer Segmentation**: RFM (Recency, Frequency, Monetary) analysis
- **AI-Powered Recommendations**: Intelligent product recommendation engine

## 🛠️ Tech Stack

- **Frontend**: Next.js 15, React, TypeScript, Tailwind CSS
- **Backend**: Node.js, Express.js
- **Database**: Microsoft SQL Server
- **UI Components**: shadcn/ui, Recharts

## 📋 Prerequisites

- [Node.js](https://nodejs.org/) (version 18 or higher)
- [Microsoft SQL Server](https://www.microsoft.com/en-us/sql-server/sql-server-downloads) (2019 or higher)
- [SQL Server Management Studio (SSMS)](https://docs.microsoft.com/en-us/sql/ssms/download-sql-server-management-studio-ssms)

## 🚀 Quick Setup

### 1. Clone and Install

```bash
git clone https://github.com/yourusername/sales-management-system.git
cd sales-management-system
npm install
cd server && npm install && cd ..
```

### 2. Database Setup

Create database in SSMS:
```sql
CREATE DATABASE SalesSystem3;
USE SalesSystem3;
```

Run these SQL files in order:
1. `database/01_create_tables.sql`
2. `database/02_stored_procedures.sql`
3. `database/03_sample_data.sql`

### 3. Environment Variables

**Frontend** - Create `.env.local`:
```env
NEXT_PUBLIC_API_URL=http://localhost:5000/api
```

**Backend** - Create `server/.env`:
```env
DB_USER=YourSQLServerUsername
DB_PASSWORD=YourSQLServerPassword
DB_NAME=SalesSystem3
DB_SERVER=YourServerName
PORT=5000
```

### 4. Start Application

**Terminal 1:**
```bash
cd server
npm start
```

**Terminal 2:**
```bash
npm run dev
```

Access: `http://localhost:3000`

## 🎨 User Roles

- **Agent**: View shops, manage inventory, process orders
- **Sales Representative**: Manage agents, view territory performance
- **Supplier**: Manage products, view orders, access BI dashboard

## 🔧 Main API Endpoints

- `POST /api/users/login` - User login
- `GET /api/products` - Get products
- `GET /api/orders` - Get orders
- `POST /api/orders` - Create order
- `GET /api/business-intelligence/sales-forecast` - Sales forecast
- `GET /api/business-intelligence/customer-segments` - Customer segments

## 🐛 Common Issues

**Database connection error:**
```bash
# Check SQL Server is running
sc query MSSQLSERVER
```

**Port in use:**
```bash
npx kill-port 5000
```

**Module errors:**
```bash
rm -rf node_modules package-lock.json
npm install
```

**SQL Server Authentication:**
1. Open SSMS → Server Properties → Security
2. Select "SQL Server and Windows Authentication mode"
3. Restart SQL Server service

## 📞 Support

Create an issue at: [GitHub Issues](https://github.com/yourusername/sales-management-system/issues)