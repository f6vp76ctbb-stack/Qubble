package com.thinkube.qubble

import com.android.installreferrer.api.InstallReferrerClient
import com.android.installreferrer.api.InstallReferrerStateListener
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "qubble/install_referrer")
            .setMethodCallHandler { call, result ->
                if (call.method == "get") readInstallReferrer(result) else result.notImplemented()
            }
    }

    // The referrer Play kept from the listing link this install came through
    // (lib/services/install_referrer.dart): a shared Daily's day and score
    // (lib/game/daily_invite.dart). Null whenever Play gives no answer; the
    // app then asks again on its next start.
    private fun readInstallReferrer(result: MethodChannel.Result) {
        val client = InstallReferrerClient.newBuilder(this).build()
        var answered = false
        fun answer(referrer: String?) = runOnUiThread {
            if (answered) return@runOnUiThread
            answered = true
            result.success(referrer)
            try {
                client.endConnection()
            } catch (e: Exception) {
                // Nothing left to release.
            }
        }
        try {
            client.startConnection(object : InstallReferrerStateListener {
                override fun onInstallReferrerSetupFinished(responseCode: Int) {
                    if (responseCode != InstallReferrerClient.InstallReferrerResponse.OK) {
                        answer(null)
                        return
                    }
                    val referrer = try {
                        client.installReferrer.installReferrer ?: ""
                    } catch (e: Exception) {
                        null
                    }
                    answer(referrer)
                }

                override fun onInstallReferrerServiceDisconnected() {
                    answer(null)
                }
            })
        } catch (e: Exception) {
            answer(null)
        }
    }
}
