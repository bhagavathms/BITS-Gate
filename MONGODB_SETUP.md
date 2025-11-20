# MongoDB Atlas Setup Guide

## Step 1: Create MongoDB Atlas Account
1. Go to [https://www.mongodb.com/cloud/atlas](https://www.mongodb.com/cloud/atlas)
2. Sign up for a free account
3. Create a new project (e.g., "BITS Gate")

## Step 2: Create a Cluster
1. Click "Build a Database"
2. Choose the **FREE** M0 tier
3. Select a cloud provider and region (preferably closest to you)
4. Name your cluster (e.g., "Cluster0")
5. Click "Create Cluster"

## Step 3: Configure Database Access
1. Go to **Database Access** (left sidebar)
2. Click "Add New Database User"
3. Create a username and strong password
4. Save these credentials securely - you'll need them!
5. Set permissions to "Read and write to any database"

## Step 4: Configure Network Access
1. Go to **Network Access** (left sidebar)
2. Click "Add IP Address"
3. Click "Allow Access from Anywhere" (for development)
   - IP: `0.0.0.0/0`
4. Click "Confirm"

## Step 5: Create Database and Collection
1. Go back to **Database** (left sidebar)
2. Click "Browse Collections"
3. Click "Add My Own Data"
4. Database name: `bits_gate_db`
5. Collection name: `gate_passes`
6. Click "Create"

## Step 6: Enable Data API
1. In the left sidebar, click **Data API**
2. Click "Enable the Data API"
3. Click "Create API Key"
4. **IMPORTANT**: Copy and save your API Key immediately - you won't see it again!
5. Note down the "URL Endpoint" (looks like: `https://data.mongodb-api.com/app/<app-id>/endpoint/data/v1`)

## Step 7: Update Your Flutter App

Open `lib/services/mongodb_service.dart` and update these constants:

```dart
static const String _apiUrl = 'YOUR_DATA_API_ENDPOINT'; // From Step 6
static const String _apiKey = 'YOUR_API_KEY'; // From Step 6
static const String _dataSource = 'Cluster0'; // Your cluster name from Step 2
```

### Example:
```dart
static const String _apiUrl = 'https://data.mongodb-api.com/app/data-abc123/endpoint/data/v1';
static const String _apiKey = 'qE3fG8hJ9kL2mN4pQ6rS8tU0vW1xY3zA5bC7dE9fG1hJ3k';
static const String _dataSource = 'Cluster0';
```

## Step 8: Test the Integration

1. Run your Flutter app
2. Create a new gate pass
3. Check if you see the success message: "✅ Pass saved to MongoDB!"
4. Go to MongoDB Atlas → Database → Browse Collections
5. You should see your gate pass data in the `gate_passes` collection!

## Troubleshooting

### Error: "Failed to save pass"
- Check if your API Key is correct
- Verify the API URL endpoint
- Make sure your cluster name matches
- Check Network Access allows your IP

### Error: "Unauthorized"
- Your API Key might be wrong
- Check Database Access user permissions

### No data showing in History
- Make sure you're logged in with the same email used to create passes
- Check MongoDB Atlas to verify data was saved
- Look at the console for error messages

## Security Note
⚠️ **Never commit your API Key to version control!**

For production, consider:
1. Using environment variables
2. Storing credentials in Flutter secure storage
3. Restricting network access to specific IPs
4. Using more restrictive database user permissions

---

Need help? Check MongoDB Atlas documentation: https://www.mongodb.com/docs/atlas/
