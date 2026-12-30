package com.iml1s.termux_flutter_ide

import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.Build
import android.util.Log
import android.content.pm.PackageManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.UUID

class MainActivity : FlutterActivity() {
    private val CHANNEL = "termux_flutter_ide/termux"
    private val NATIVE_TERMINAL_CHANNEL = "termux_flutter_ide/native_terminal"
    
    // Native terminal manager for true PTY sessions
    private lateinit var terminalManager: TermuxTerminalManager
    
    companion object {
        const val TERMUX_PACKAGE = "com.termux"
        const val TERMUX_RUN_COMMAND_SERVICE = "com.termux.app.RunCommandService"
        const val TERMUX_RUN_COMMAND_ACTION = "com.termux.RUN_COMMAND"
        
        // Termux intent extras
        const val EXTRA_COMMAND_PATH = "com.termux.RUN_COMMAND_PATH"
        const val EXTRA_ARGUMENTS = "com.termux.RUN_COMMAND_ARGUMENTS"
        const val EXTRA_WORKDIR = "com.termux.RUN_COMMAND_WORKDIR"
        const val EXTRA_BACKGROUND = "com.termux.RUN_COMMAND_BACKGROUND"
        const val EXTRA_SESSION_ACTION = "com.termux.RUN_COMMAND_SESSION_ACTION"
        const val EXTRA_PENDING_INTENT = "com.termux.RUN_COMMAND_PENDING_INTENT"

        // Termux result extras
        const val RESULT_STDOUT = "stdout"
        const val RESULT_STDERR = "stderr"
        const val RESULT_EXIT_CODE = "exitCode"
        
        const val ACTION_RECEIVE_RESULT = "com.iml1s.termux_flutter_ide.ACTION_RECEIVE_RESULT"
    }
    
    private val pendingResults = mutableMapOf<String, MethodChannel.Result>()
    
    private val resultReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            Log.d("MainActivity", "onReceive: Bridge broadcast received!")
            
            // Log all extras for debugging
            intent.extras?.keySet()?.forEach { key ->
                Log.d("MainActivity", "Extra: $key = ${intent.extras?.get(key)}")
            }

            var bundle = intent.getBundleExtra("com.termux.execute.result")
            if (bundle == null) {
                // Some versions/actions might use just "result"
                bundle = intent.getBundleExtra("result")
            }

            if (bundle != null) {
                Log.d("MainActivity", "Result Bundle found")
                bundle.keySet().forEach { key ->
                    Log.d("MainActivity", "Bundle Extra: $key = ${bundle.get(key)}")
                }
            }

            val requestId = intent.getStringExtra("requestId")
            if (requestId == null) {
                Log.e("MainActivity", "onReceive: requestId is NULL!")
                return
            }
            
            val result = pendingResults.remove(requestId)
            if (result == null) {
                Log.e("MainActivity", "onReceive: No pending result found for $requestId")
                // Log all pending request IDs for debugging
                Log.d("MainActivity", "Pending IDs: ${pendingResults.keys}")
                return
            }
            
            val stdout = bundle?.getString(RESULT_STDOUT) ?: intent.getStringExtra(RESULT_STDOUT) ?: ""
            val stderr = bundle?.getString(RESULT_STDERR) ?: intent.getStringExtra(RESULT_STDERR) ?: ""
            val exitCode = bundle?.getInt(RESULT_EXIT_CODE) ?: intent.getIntExtra(RESULT_EXIT_CODE, -1)
            
            Log.d("MainActivity", "Received result for $requestId: exitCode=$exitCode")
            Log.d("MainActivity", "STDOUT: $stdout")
            Log.d("MainActivity", "STDERR: $stderr")
            
            result.success(mapOf(
                "success" to (exitCode == 0),
                "exitCode" to exitCode,
                "stdout" to stdout,
                "stderr" to stderr
            ))
        }
    }

    override fun onDestroy() {
        super.onDestroy()
        unregisterReceiver(resultReceiver)
    }
    
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        // Register receiver for Termux results
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            registerReceiver(resultReceiver, IntentFilter(ACTION_RECEIVE_RESULT), Context.RECEIVER_EXPORTED)
        } else {
            registerReceiver(resultReceiver, IntentFilter(ACTION_RECEIVE_RESULT))
        }
        
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "isTermuxInstalled" -> {
                    result.success(isTermuxInstalled())
                }
                "getTermuxUid" -> {
                    result.success(getTermuxUid())
                }
                "executeCommand" -> {
                    val command = call.argument<String>("command")
                    val workingDirectory = call.argument<String>("workingDirectory")
                    val background = call.argument<Boolean>("background") ?: false
                    
                    if (command != null) {
                        executeTermuxCommand(command, workingDirectory, background, result)
                    } else {
                        result.error("INVALID_ARGUMENT", "Command is required", null)
                    }
                }
                "openTermux" -> {
                    result.success(openTermux())
                }
                "openTermuxSettings" -> {
                    result.success(openTermuxSettings())
                }
                "openBatteryOptimizationSettings" -> {
                    result.success(openBatteryOptimizationSettings())
                }
                "canDrawOverlays" -> {
                    result.success(canDrawOverlays())
                }
                "getTermuxPackageInstaller" -> {
                    result.success(getTermuxPackageInstaller())
                }
                "checkPermission" -> {
                    val permission = call.argument<String>("permission")
                    if (permission != null) {
                        result.success(checkSelfPermission(permission) == PackageManager.PERMISSION_GRANTED)
                    } else {
                        result.error("INVALID_ARGUMENT", "Permission name is required", null)
                    }
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
        
        // Initialize native terminal manager
        terminalManager = TermuxTerminalManager(this)
        
        // Set up native terminal MethodChannel
        val nativeTerminalChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, NATIVE_TERMINAL_CHANNEL)
        terminalManager.setOutputChannel(nativeTerminalChannel)
        
        nativeTerminalChannel.setMethodCallHandler { call, result ->
            when (call.method) {
                "createSession" -> {
                    val cwd = call.argument<String>("cwd")
                    val shellPath = call.argument<String>("shellPath")
                    val sessionId = terminalManager.createSession(cwd, shellPath)
                    result.success(sessionId)
                }
                "initializeSession" -> {
                    val sessionId = call.argument<String>("sessionId")
                    val columns = call.argument<Int>("columns") ?: 80
                    val rows = call.argument<Int>("rows") ?: 24
                    if (sessionId != null) {
                        result.success(terminalManager.initializeSession(sessionId, columns, rows))
                    } else {
                        result.error("INVALID_ARGUMENT", "sessionId is required", null)
                    }
                }
                "writeToSession" -> {
                    val sessionId = call.argument<String>("sessionId")
                    val data = call.argument<String>("data")
                    if (sessionId != null && data != null) {
                        result.success(terminalManager.writeToSession(sessionId, data))
                    } else {
                        result.error("INVALID_ARGUMENT", "sessionId and data are required", null)
                    }
                }
                "resizeSession" -> {
                    val sessionId = call.argument<String>("sessionId")
                    val columns = call.argument<Int>("columns") ?: 80
                    val rows = call.argument<Int>("rows") ?: 24
                    if (sessionId != null) {
                        result.success(terminalManager.resizeSession(sessionId, columns, rows))
                    } else {
                        result.error("INVALID_ARGUMENT", "sessionId is required", null)
                    }
                }
                "getSessionCwd" -> {
                    val sessionId = call.argument<String>("sessionId")
                    if (sessionId != null) {
                        result.success(terminalManager.getSessionCwd(sessionId))
                    } else {
                        result.error("INVALID_ARGUMENT", "sessionId is required", null)
                    }
                }
                "isSessionRunning" -> {
                    val sessionId = call.argument<String>("sessionId")
                    if (sessionId != null) {
                        result.success(terminalManager.isSessionRunning(sessionId))
                    } else {
                        result.error("INVALID_ARGUMENT", "sessionId is required", null)
                    }
                }
                "closeSession" -> {
                    val sessionId = call.argument<String>("sessionId")
                    if (sessionId != null) {
                        result.success(terminalManager.closeSession(sessionId))
                    } else {
                        result.error("INVALID_ARGUMENT", "sessionId is required", null)
                    }
                }
                "getActiveSessions" -> {
                    result.success(terminalManager.getActiveSessions())
                }
                "getSessionCount" -> {
                    result.success(terminalManager.getSessionCount())
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }
    
    private fun isTermuxInstalled(): Boolean {
        return try {
            packageManager.getPackageInfo(TERMUX_PACKAGE, 0)
            true
        } catch (e: PackageManager.NameNotFoundException) {
            false
        }
    }

    private fun getTermuxUid(): Int? {
        return try {
            val uid = if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.N) {
                packageManager.getPackageUid(TERMUX_PACKAGE, 0)
            } else {
                packageManager.getApplicationInfo(TERMUX_PACKAGE, 0).uid
            }
            Log.d("MainActivity", "Termux UID = $uid")
            uid
        } catch (e: Exception) {
            Log.d("MainActivity", "Failed to get Termux UID: ${e.message}")
            null
        }
    }

    private fun getTermuxPackageInstaller(): String? {
        return try {
            if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.R) {
                packageManager.getInstallSourceInfo(TERMUX_PACKAGE).installingPackageName
            } else {
                @Suppress("DEPRECATION")
                packageManager.getInstallerPackageName(TERMUX_PACKAGE)
            }
        } catch (e: Exception) {
            Log.d("MainActivity", "Failed to get Termux installer: ${e.message}")
            null
        }
    }
    
    private fun executeTermuxCommand(
        command: String,
        workingDirectory: String?,
        background: Boolean,
        result: MethodChannel.Result
    ) {
        Log.d("MainActivity", "Executing Termux command: $command (background=$background)")
        val permission = "com.termux.permission.RUN_COMMAND"
        if (checkSelfPermission(permission) != PackageManager.PERMISSION_GRANTED) {
            requestPermissions(arrayOf(permission), 1001)
            // Save pending command to execute after permission granted?
            // For now, just return error asking user to retry
            result.error("PERMISSION_DENIED", "Permission not granted. Please retry allow the permission.", null)
            return
        }

        try {
            val requestId = UUID.randomUUID().toString()
            pendingResults[requestId] = result
            
            // Create PendingIntent for result
            val resultIntent = Intent(ACTION_RECEIVE_RESULT).apply {
                setPackage(packageName)
                putExtra("requestId", requestId)
            }
            
            val pendingIntentFlags = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_MUTABLE
            } else {
                PendingIntent.FLAG_UPDATE_CURRENT
            }
            
            val pendingIntent = PendingIntent.getBroadcast(
                this, requestId.hashCode(), resultIntent, pendingIntentFlags
            )

            // Run the command via the Termux RunCommandService
            val intent = Intent().apply {
                setClassName(TERMUX_PACKAGE, TERMUX_RUN_COMMAND_SERVICE)
                action = TERMUX_RUN_COMMAND_ACTION
                
                // To support complex commands (pipes, redirects, quotes, ...), run them through the Termux shell
                val termuxSh = "/data/data/com.termux/files/usr/bin/sh"
                putExtra(EXTRA_COMMAND_PATH, termuxSh)
                putExtra(EXTRA_ARGUMENTS, arrayOf("-c", command))
                
                // Set the working directory
                workingDirectory?.let {
                    putExtra(EXTRA_WORKDIR, it)
                }
                
                // Set whether to run in the background
                putExtra(EXTRA_BACKGROUND, background)
                
                // Set the session behaviour:
                // "0" = RUN_AND_SWITCH_TO_NEW_SESSION (new tab, shown) - foreground execution
                // "1" = RUN_AND_KEEP_CURRENT_SESSION (background) - background execution
                // Note: this must be a String
                putExtra(EXTRA_SESSION_ACTION, if (background) "1" else "0")
                
                // Add a PendingIntent that returns the result
                putExtra(EXTRA_PENDING_INTENT, pendingIntent)
            }
            
            // Start the service - Android 12+ restricts background services
            Log.d("MainActivity", "Starting RunCommandService for requestId: $requestId")
            try {
                // Android 12+ requires startForegroundService while in the background
                // but the Termux RunCommandService may not support a foreground service,
                // so try a regular startService and catch the exception if it fails
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                    // Android 12+: try the regular way first; it throws if it fails
                    startService(intent)
                } else {
                    startService(intent)
                }
                Log.d("MainActivity", "Intent sent to Termux")
            } catch (e: Exception) {
                Log.e("MainActivity", "Failed to start Termux service", e)
                pendingResults.remove(requestId)
                
                // Check whether this is a background service restriction error
                val isBackgroundRestriction = e.javaClass.simpleName.contains("BackgroundService")
                val errorMessage = if (isBackgroundRestriction) {
                    "Cannot start the Termux service in the background. Make sure the app is in the foreground when running commands."
                } else {
                    e.message ?: "Unknown error starting Termux service"
                }
                
                result.success(mapOf(
                    "success" to false,
                    "exitCode" to -1,
                    "stdout" to "",
                    "stderr" to errorMessage
                ))
                return
            }
            
            // Timeout: if no result arrives within 15 seconds, report failure and clean up
            android.os.Handler(android.os.Looper.getMainLooper()).postDelayed({
                val leftover = pendingResults.remove(requestId)
                if (leftover != null) {
                    Log.e("MainActivity", "Command timeout for $requestId")
                    leftover.success(mapOf(
                        "success" to false,
                        "exitCode" to -1,
                        "stdout" to "",
                        "stderr" to "Command timed out in Native layer"
                    ))
                }
            }, 15000)
            
            // Note: success is now returned via BroadCastReceiver or this timeout handler            
        } catch (e: Exception) {
            Log.e("MainActivity", "Error executing Termux command", e)
            result.success(mapOf(
                "success" to false,
                "exitCode" to -1,
                "stdout" to "",
                "stderr" to (e.message ?: "Unknown error")
            ))
        }
    }
    
    private fun openTermux(): Boolean {
        return try {
            val intent = packageManager.getLaunchIntentForPackage(TERMUX_PACKAGE)
            if (intent != null) {
                startActivity(intent)
                true
            } else {
                false
            }
        } catch (e: Exception) {
            false
        }
    }

    private fun openTermuxSettings(): Boolean {
        return try {
            // ACTION_MANAGE_OVERLAY_PERMISSION
            val intent = Intent(android.provider.Settings.ACTION_MANAGE_OVERLAY_PERMISSION).apply {
                data = android.net.Uri.parse("package:$TERMUX_PACKAGE")
                flags = Intent.FLAG_ACTIVITY_NEW_TASK
            }
            startActivity(intent)
            true
        } catch (e: Exception) {
            Log.e("MainActivity", "Failed to open overlay settings", e)
            try {
                // Fallback to generic settings if overlay specific fails
                 val intent = Intent(android.provider.Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                    data = android.net.Uri.parse("package:$TERMUX_PACKAGE")
                    flags = Intent.FLAG_ACTIVITY_NEW_TASK
                }
                startActivity(intent)
                true
            } catch (ex: Exception) {
                false
            }
        }
    }

    private fun openBatteryOptimizationSettings(): Boolean {
        return try {
            val intent = Intent(android.provider.Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK
            }
            startActivity(intent)
            true
        } catch (e: Exception) {
            Log.e("MainActivity", "Failed to open battery optimization settings", e)
            false
        }
    }

    private fun canDrawOverlays(): Boolean {
        return if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.M) {
            android.provider.Settings.canDrawOverlays(this)
        } else {
            true // Pre-M doesn't need this permission
        }
    }
}
