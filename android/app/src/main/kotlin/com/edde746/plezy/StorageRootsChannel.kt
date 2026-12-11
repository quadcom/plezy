package com.edde746.plezy

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.os.storage.StorageManager
import android.provider.Settings
import android.util.Log
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File

/**
 * Storage roots for the "Plezy" download folder (local/plans/download-quality-and-folder.md).
 *
 * Lists every mounted storage the device has (phone storage, SD card, adopted USB) so Adrian can
 * pick the root the `Plezy` folder goes in, and handles Android's "All files access" switch
 * (MANAGE_EXTERNAL_STORAGE), without which an app cannot write outside its own folders on
 * Android 11+. Older Android has neither, so the Dart side keeps downloads in app storage there.
 */
internal class StorageRootsChannel(private val activity: Activity) {
  companion object {
    private const val TAG = "StorageRootsChannel"
    private const val CHANNEL = "com.plezy/storage_roots"
  }

  fun attach(messenger: BinaryMessenger) {
    MethodChannel(messenger, CHANNEL).setMethodCallHandler(::onMethodCall)
  }

  private fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
    when (call.method) {
      "getRoots" -> result.success(roots())
      "hasAllFilesAccess" -> result.success(hasAllFilesAccess())
      "openAllFilesAccessSettings" -> result.success(openAllFilesAccessSettings())
      "appFolderOnRoot" -> result.success(appFolderOnRoot(call.argument<String>("root")))
      else -> result.notImplemented()
    }
  }

  private fun roots(): List<Map<String, Any?>> {
    if (Build.VERSION.SDK_INT < Build.VERSION_CODES.R) return emptyList()
    val manager = activity.getSystemService(Context.STORAGE_SERVICE) as? StorageManager ?: return emptyList()
    return manager.storageVolumes.mapNotNull { volume ->
      if (volume.state != Environment.MEDIA_MOUNTED) return@mapNotNull null
      val dir = volume.directory ?: return@mapNotNull null
      mapOf(
        "path" to dir.absolutePath,
        "label" to (volume.getDescription(activity) ?: dir.name),
        "primary" to volume.isPrimary,
        "removable" to volume.isRemovable,
        "freeBytes" to safeFreeBytes(dir),
      )
    }
  }

  private fun safeFreeBytes(dir: File): Long? = try {
    dir.usableSpace
  } catch (e: SecurityException) {
    null
  }

  private fun hasAllFilesAccess(): Boolean =
    Build.VERSION.SDK_INT >= Build.VERSION_CODES.R && Environment.isExternalStorageManager()

  /** Opens the system switch for this app; false when the device has no such page (many TVs). */
  private fun openAllFilesAccessSettings(): Boolean {
    if (Build.VERSION.SDK_INT < Build.VERSION_CODES.R) return false
    val perApp = Intent(Settings.ACTION_MANAGE_APP_ALL_FILES_ACCESS_PERMISSION)
      .setData(Uri.parse("package:${activity.packageName}"))
    val general = Intent(Settings.ACTION_MANAGE_ALL_FILES_ACCESS_PERMISSION)
    for (intent in listOf(perApp, general)) {
      try {
        activity.startActivity(intent)
        return true
      } catch (e: ActivityNotFoundException) {
        Log.i(TAG, "No all-files-access page for ${intent.action}")
      } catch (e: SecurityException) {
        Log.w(TAG, "All-files-access page refused", e)
      }
    }
    return false
  }

  /**
   * This app's own folder on the volume at [root] (`<root>/Android/data/<app>/files`): always
   * writable without any permission, the fallback when the root itself cannot be written.
   */
  private fun appFolderOnRoot(root: String?): String? {
    if (root == null) return null
    return activity.getExternalFilesDirs(null)
      .filterNotNull()
      .firstOrNull { it.absolutePath.startsWith(root.trimEnd('/') + "/") }
      ?.absolutePath
  }
}
