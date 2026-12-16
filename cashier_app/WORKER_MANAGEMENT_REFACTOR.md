# Worker Management System Refactor

## Overview

This refactor fixes the fundamental flaw in the "My Workers" logic where the system was displaying all users with the "worker" role instead of only workers who have accepted invitations from the current admin.

## ❌ Problems in Previous Implementation

1. **Role ≠ Relationship**: Just because a user has the role "worker" doesn't mean they work for another user
2. **No Invitation Acceptance Check**: Users were listed as workers just because they had the role or were invited
3. **Global Invitation Visibility**: All users could see all invitations and their states
4. **Privacy Issues**: Workers could see invitations from other admins
5. **No Invitation Expiry**: Invitations could remain pending indefinitely
6. **Manual Relationship Management**: No automated cleanup or validation

## ✅ New Architecture

### Data Model

#### Collections Structure:
```
users (roles collection):
{
  "uid": "user123",
  "name": "John Doe", 
  "role": "manager", // or "worker"
  ...
}

invitations collection:
{
  "senderId": "manager123",
  "receiverId": "worker456", 
  "status": "pending", // or "accepted" / "rejected" / "canceled" / "expired"
  "sentAt": timestamp,
  "expiresAt": timestamp, // NEW: Invitation expiry
  "acceptedAt": timestamp, // NEW: Acceptance timestamp
  "rejectedAt": timestamp, // NEW: Rejection timestamp
  "canceledAt": timestamp, // NEW: Cancellation timestamp
  "expiredAt": timestamp   // NEW: Expiry timestamp
}

workerAdminRelationships collection:
{
  "adminId": "manager123",
  "workerId": "worker456",
  "status": "active", // or "inactive"
  "createdAt": timestamp,
  "terminatedAt": timestamp, // NEW: Termination timestamp
  "terminationReason": "rejected" // NEW: Why relationship ended
}
```

### Key Changes

1. **New Service**: `WorkerManagementService` handles all worker-invitation logic
2. **Proper Filtering**: "My Workers" now only shows workers who accepted invitations
3. **Secure Invitations**: Only sender and receiver can see invitations
4. **Migration Support**: Backward compatibility with existing data
5. **Invitation Expiry**: Automatic expiry after 7 days (configurable)
6. **Enhanced Security**: Granular Firestore rules with proper access control
7. **Cloud Functions**: Automated relationship management and cleanup
8. **Performance Optimization**: Proper Firestore indexes for all queries

## 🔧 Implementation Details

### New Files Created:

1. **`lib/services/worker_management_service.dart`**
   - Core service for worker management
   - Handles invitations, relationships, and filtering
   - **NEW**: Invitation expiry functionality
   - **NEW**: Cancel invitation capability
   - **NEW**: Expired invitation cleanup

2. **`lib/services/worker_migration_service.dart`**
   - Migration service for transitioning from old to new system
   - Creates accepted invitations for existing worker-admin relationships

3. **`lib/features/profile/application/pages/worker_migration_page.dart`**
   - Admin interface for running migration
   - View migration status and cleanup options

4. **`firestore.rules`**
   - **ENHANCED**: Advanced security rules for invitations and relationships
   - **NEW**: Granular access control (create, read, update, delete)
   - **NEW**: Status-based update permissions

5. **`firestore.indexes.json`**
   - **NEW**: Performance optimization indexes for all queries
   - Ensures optimal query performance at scale

6. **`cloud-functions/invitation-management.js`**
   - **NEW**: Automated invitation management
   - **NEW**: Relationship auto-creation on acceptance
   - **NEW**: Automatic invitation expiry
   - **NEW**: Cleanup of old expired invitations
   - **NEW**: Push notifications for new invitations
   - **NEW**: Invitation validation

### Modified Files:

1. **`lib/features/profile/application/bloc/manage_workers_cubit.dart`**
   - Updated to use new `WorkerManagementService`
   - Removed old role-based filtering logic
   - **NEW**: Cancel invitation functionality
   - **NEW**: Enhanced status handling (expired, canceled)

2. **`lib/features/profile/application/pages/profile_page.dart`**
   - Updated `_fetchMyWorkers()` to use new service
   - Fixed field names in UI (workerName, adminName)
   - **NEW**: Expired invitation display
   - **NEW**: Cancel invitation UI
   - **NEW**: Enhanced status tags

3. **`lib/services/worker_earnings_service.dart`**
   - Updated to use new worker filtering logic
   - Maintains backward compatibility

## 🚀 Usage Instructions

### For Admins:

1. **View My Workers**: Only workers who accepted your invitations will appear
2. **Send Invitations**: Search for workers and send invitations (expire in 7 days)
3. **Track Invitations**: View sent invitations and their status (pending, accepted, rejected, canceled, expired)
4. **Cancel Invitations**: Cancel pending invitations before they're accepted
5. **Run Migration**: Use the migration page to transition existing data

### For Workers:

1. **View Received Invitations**: See invitations from admins
2. **Accept/Reject**: Accept or reject pending invitations (expired invitations cannot be accepted)
3. **Privacy**: Only see invitations meant for you

### Migration Process:

1. **Access Migration Page**: Navigate to the worker migration page
2. **Check Status**: View current migration status
3. **Run Migration**: Click "Run Migration" to create invitations for existing relationships
4. **Verify**: Check that workers now appear correctly in "My Workers" lists

## 🔐 Security Features

### Enhanced Firestore Rules:
- **Invitations**: 
  - Read: Only sender and receiver
  - Create: Only authenticated users (admins)
  - Update: Only receiver can accept/reject, sender can cancel
  - Delete: Only sender can delete
- **Relationships**: Only admin and worker can access their relationship
- **User Data**: Users can only access their own data

### Privacy Improvements:
- Workers only see invitations meant for them
- Admins only see their own sent invitations
- No global visibility of all invitations
- Expired invitations are clearly marked and cannot be accepted

## 📊 Data Flow

### Before (Incorrect):
```
Admin → Query all users with role="worker" → Display all workers
```

### After (Correct):
```
Admin → Query accepted invitations where senderId=adminId → 
Get worker IDs → Fetch worker details → Display only accepted workers
```

### New Enhanced Flow:
```
Admin → Send invitation (with expiry) → Worker receives notification →
Worker accepts/rejects → Auto-create relationship → Display in "My Workers"
```

## 🧪 Testing

### Test Scenarios:

1. **Admin sends invitation to worker**
   - Worker should appear in "Invitable Users" search
   - Invitation should be created with "pending" status and expiry date
   - Worker should receive notification (if FCM configured)

2. **Worker accepts invitation**
   - Invitation status should change to "accepted"
   - Worker should appear in admin's "My Workers" list
   - Relationship should be automatically created
   - Worker earnings should be initialized

3. **Worker rejects invitation**
   - Invitation status should change to "rejected"
   - Worker should not appear in admin's "My Workers" list
   - Any existing relationships should be deactivated

4. **Admin cancels invitation**
   - Invitation status should change to "canceled"
   - Worker should not be able to accept it
   - Any existing relationships should be deactivated

5. **Invitation expires**
   - Invitation status should change to "expired"
   - Worker should not be able to accept it
   - UI should clearly show expired status

6. **Migration process**
   - Existing worker-admin relationships should be converted to accepted invitations
   - "My Workers" lists should show correct workers after migration

## 🔄 Backward Compatibility

The system maintains backward compatibility through:

1. **Fallback Logic**: If no `adminUserId` is provided, falls back to old role-based logic
2. **Migration Support**: Existing relationships can be converted to invitations
3. **Gradual Transition**: Old and new systems can coexist during transition

## 🚨 Important Notes

1. **Migration Required**: Run the migration to transition existing data
2. **Firestore Rules**: Deploy the new security rules to secure invitations
3. **Indexes**: Deploy the indexes configuration for optimal performance
4. **Cloud Functions**: Deploy the Cloud Functions for automated management (optional but recommended)
5. **Testing**: Test thoroughly before deploying to production
6. **Data Backup**: Backup your Firestore data before running migration

## 📝 API Reference

### WorkerManagementService Methods:

- `getMyWorkers(String adminId)`: Get workers who accepted invitations
- `getInvitableUsers(String adminId, String searchQuery)`: Get users who can be invited
- `sendInvitation(String adminId, String workerId, {Duration? expiryDuration})`: Send invitation with optional expiry
- `acceptInvitation(String invitationId, String workerId)`: Accept invitation (checks expiry)
- `rejectInvitation(String invitationId, String workerId)`: Reject invitation
- `cancelInvitation(String invitationId, String adminId)`: Cancel invitation (admin only)
- `getSentInvitations(String adminId)`: Get admin's sent invitations (includes expiry status)
- `getReceivedInvitations(String workerId)`: Get worker's received invitations (includes expiry status)
- `removeWorker(String adminId, String workerId)`: Remove worker from team
- `cleanupExpiredInvitations()`: Clean up expired invitations (for maintenance)

### MigrationService Methods:

- `runMigrationIfNeeded()`: Run migration if not already completed
- `getMigrationStatus()`: Get current migration status
- `cleanupMigratedData()`: Remove migrated data (for testing)

### Cloud Functions (Optional):

- `onInvitationAccepted`: Auto-create relationships when invitations are accepted
- `onInvitationRejectedOrCanceled`: Clean up relationships when invitations are rejected/canceled
- `expireInvitations`: Automatically expire invitations (scheduled)
- `cleanupOldInvitations`: Clean up old expired invitations (scheduled)
- `sendInvitationNotification`: Send push notifications for new invitations
- `validateInvitation`: Validate invitations before creation

## 🎯 Benefits

1. **Correct Logic**: Only shows workers who actually accepted invitations
2. **Privacy**: Users only see relevant invitations
3. **Security**: Proper Firestore rules protect sensitive data
4. **Scalability**: Proper relationship management for large systems
5. **Maintainability**: Clean separation of concerns with dedicated services
6. **Performance**: Optimized queries with proper indexes
7. **Automation**: Cloud Functions handle repetitive tasks
8. **User Experience**: Clear status indicators and expiry handling
9. **Data Integrity**: Validation and cleanup prevent data inconsistencies
10. **Future-Proof**: Extensible architecture for additional features

## 🔮 Future Enhancements

1. **Push Notifications**: FCM integration for real-time updates
2. **Audit Trail**: Complete history of invitation and relationship changes
3. **Multi-Tenancy**: Support for multiple admins per worker
4. **Bulk Operations**: Send invitations to multiple workers at once
5. **Advanced Analytics**: Track invitation acceptance rates and patterns
6. **Custom Expiry**: Different expiry periods for different invitation types
7. **Invitation Templates**: Predefined invitation messages
8. **Worker Categories**: Group workers by skills or departments 