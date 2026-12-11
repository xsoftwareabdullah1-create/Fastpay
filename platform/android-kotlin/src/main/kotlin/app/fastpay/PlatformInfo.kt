package app.fastpay

/** Android platform adapter placeholder; the Flutter app remains the UI owner. */
object PlatformInfo {
    const val MODULE_STATUS = "adapter-scaffold"
    fun supportsBiometricPrompt(): Boolean = false // Not wired or enabled in this prototype.
}
