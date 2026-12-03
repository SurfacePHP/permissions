package dev.surfacephp.plugins.permissions;

import android.app.Activity;
import android.content.pm.PackageInfo;
import android.content.pm.PackageManager;
import android.content.pm.PermissionInfo;
import dev.surfacephp.app.SurfacePlugin;
import java.util.Arrays;
import java.util.function.Consumer;
import org.json.JSONObject;
import org.json.JSONException;

public final class Permissions implements SurfacePlugin {
    private static final int REQUEST_CODE = 4302;
    private Consumer<JSONObject> pending;
    private String requested;

    private static JSONObject result(String permission, boolean granted, boolean rationale) {
        try {
            return new JSONObject().put("ok", true).put("value", new JSONObject()
                .put("permission", permission).put("granted", granted).put("shouldShowRationale", rationale));
        } catch (JSONException impossible) {
            throw new IllegalStateException(impossible);
        }
    }

    private static JSONObject error(String message) {
        try {
            return new JSONObject().put("ok", false).put("error", message);
        } catch (JSONException impossible) {
            throw new IllegalStateException(impossible);
        }
    }

    private Activity requester;

    @Override
    public void call(Activity activity, String operation, JSONObject payload, Consumer<JSONObject> complete) {
        Object name = payload.opt("permission");
        if (!(name instanceof String) || ((String) name).isEmpty()) {
            complete.accept(error("Permission name required"));
            return;
        }
        String permission = (String) name;
        try {
            PackageManager manager = activity.getPackageManager();
            PackageInfo info = manager.getPackageInfo(activity.getPackageName(), PackageManager.GET_PERMISSIONS);
            if (info.requestedPermissions == null || !Arrays.asList(info.requestedPermissions).contains(permission)) {
                complete.accept(error("Permission is not declared in the application manifest"));
                return;
            }
            boolean granted = activity.checkSelfPermission(permission) == PackageManager.PERMISSION_GRANTED;
            if (operation.equals("status") || (operation.equals("request") && granted)) {
                complete.accept(result(permission, granted, activity.shouldShowRequestPermissionRationale(permission)));
                return;
            }
            if (!operation.equals("request")) {
                complete.accept(error("Unknown operation"));
                return;
            }
            PermissionInfo metadata = manager.getPermissionInfo(permission, 0);
            if (metadata.getProtection() != PermissionInfo.PROTECTION_DANGEROUS) {
                complete.accept(error("Permission cannot be requested through a runtime prompt"));
                return;
            }
            if (pending != null) {
                complete.accept(error("A permission request is already in progress"));
                return;
            }
            pending = complete;
            requested = permission;
            requester = activity;
            try {
                activity.requestPermissions(new String[]{permission}, REQUEST_CODE);
            } catch (RuntimeException failure) {
                pending = null;
                requested = null;
                requester = null;
                complete.accept(error("Cannot launch permission prompt"));
            }
        } catch (Exception failure) {
            complete.accept(error("Cannot inspect permission"));
        }
    }

    @Override
    public void onRequestPermissionsResult(int requestCode, String[] permissions, int[] grantResults) {
        if (requestCode != REQUEST_CODE || pending == null) return;
        Consumer<JSONObject> complete = pending;
        String permission = requested;
        Activity activity = requester;
        pending = null;
        requested = null;
        requester = null;
        if (permissions.length != 1 || grantResults.length != 1 || !permission.equals(permissions[0])) {
            complete.accept(error("Permission request interrupted"));
            return;
        }
        complete.accept(result(permission, grantResults[0] == PackageManager.PERMISSION_GRANTED,
            activity.shouldShowRequestPermissionRationale(permission)));
    }
}
