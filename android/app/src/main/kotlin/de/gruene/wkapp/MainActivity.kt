package de.gruene.wkapp

import android.app.Activity
import android.content.Intent
import android.os.Bundle
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        // Android relaunches a killed app from the recent apps with the link it was originally opened with.
        // Drop the link so it isn't handled again, e.g. a guest invitation that was already accepted.
        if ((intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY) != 0) intent.data = null
        super.onCreate(savedInstanceState)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MfaSetupLinkChannel.channel =
            MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "de.gruene.wkapp/mfa_setup_link")
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        MfaSetupLinkChannel.channel = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}

/**
 * Hand MFA setup links (`https://app.gruene.de/mfa-setup#url=<activation token url>`) to Flutter in the background.
 * Normal deep linking would change the currently open route/in-app browser.
 * If the link launches the app, hand it to Flutter's deep linking normally instead, see `router.dart`.
 */
class MfaSetupLinkActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val link = intent.data
        val channel = MfaSetupLinkChannel.channel
        if (channel != null) {
            channel.invokeMethod("onLink", link.toString())
        } else {
            startActivity(Intent(Intent.ACTION_VIEW, link, this, MainActivity::class.java))
        }
        finish()
    }
}

object MfaSetupLinkChannel {
    var channel: MethodChannel? = null
}
