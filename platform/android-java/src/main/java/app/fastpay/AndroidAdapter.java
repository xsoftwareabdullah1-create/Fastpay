package app.fastpay;

/** Java compatibility adapter scaffold for Android host integration. */
public final class AndroidAdapter {
    private AndroidAdapter() {}
    public static String moduleStatus() { return "adapter-scaffold"; }
    public static boolean isNativeCameraScannerEnabled() { return false; }
}
