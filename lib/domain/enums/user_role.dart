enum UserRole { client, worker, admin }

extension UserRoleX on UserRole {
  String get value {
    switch (this) {
      case UserRole.client:
        return 'client';
      case UserRole.worker:
        return 'worker';
      case UserRole.admin:
        return 'admin';
    }
  }

  static UserRole fromValue(String value) {
    switch (value) {
      case 'client':
        return UserRole.client;
      case 'worker':
        return UserRole.worker;
      case 'admin':
        return UserRole.admin;
      default:
        return UserRole.client;
    }
  }
}

enum AccountStatus { pending, active, suspended, banned, deleted }

extension AccountStatusX on AccountStatus {
  String get value {
    switch (this) {
      case AccountStatus.pending:
        return 'pending';
      case AccountStatus.active:
        return 'active';
      case AccountStatus.suspended:
        return 'suspended';
      case AccountStatus.banned:
        return 'banned';
      case AccountStatus.deleted:
        return 'deleted';
    }
  }

  static AccountStatus fromValue(String value) {
    switch (value) {
      case 'pending':
        return AccountStatus.pending;
      case 'active':
        return AccountStatus.active;
      case 'suspended':
        return AccountStatus.suspended;
      case 'banned':
        return AccountStatus.banned;
      case 'deleted':
        return AccountStatus.deleted;
      default:
        return AccountStatus.pending;
    }
  }
}

