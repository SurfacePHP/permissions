# SurfacePHP Permissions

Optional Android plugin (`surfacephp/permissions`, MIT).

```php
use Surface\Permissions\Permissions;

Permissions::status('android.permission.CAMERA')->then(fn (array $status) => null);
// Invoke from an explicit user action:
Permissions::request('android.permission.CAMERA')->then(fn (array $status) => null);
```

Both methods return a `Surface\NativeRequest` resolving to `permission`, `granted`, and `shouldShowRationale`. The permission must be declared in the application's manifest (for example by an installed camera plugin). This package declares no permissions of its own. `status()` does not prompt; `request()` explicitly invokes Android's runtime permission dialog for a dangerous permission that is not already granted. Other ungranted permissions cannot be requested this way. Android controls denial and future prompt availability; `shouldShowRationale` does not distinguish every denial state. One permission request can be active at a time.
