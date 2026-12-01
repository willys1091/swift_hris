extension L10n {
    enum Auth {
        static var welcomeTitle: String { L10n.t("Welcome to AGLIFT HRIS", "Selamat Datang di AGLIFT HRIS") }
        static var signInSubtitle: String { L10n.t("Please sign in to your account", "Silakan masuk ke akun Anda") }
        static var emailHint: String { L10n.t("Enter your email", "Masukkan email Anda") }
        static var passwordHint: String { L10n.t("Password", "Kata Sandi") }
        static var forgotPassword: String { L10n.t("Forgot Password?", "Lupa Kata Sandi?") }
        static var login: String { L10n.t("Login", "Masuk") }
        static var emailRequired: String { L10n.t("Email is required", "Email wajib diisi") }
        static var passwordRequired: String { L10n.t("Password is required", "Kata sandi wajib diisi") }

        static var resetPassword: String { L10n.t("Reset Password", "Atur Ulang Kata Sandi") }
        static var resetPasswordSubtitle: String {
            L10n.t(
                "Enter your email to receive a password reset link.",
                "Masukkan email Anda untuk menerima tautan atur ulang kata sandi."
            )
        }
        static var resetLinkSent: String {
            L10n.t("Reset link sent to your email!", "Tautan atur ulang telah dikirim ke email Anda!")
        }
        static var backToLogin: String { L10n.t("Back to Login", "Kembali ke Halaman Masuk") }

        static var errorInvalidResponse: String { L10n.t("Invalid response format.", "Format respons tidak valid.") }
        static var errorFetchUser: String { L10n.t("Failed to retrieve user data.", "Gagal mengambil data pengguna.") }
        static var errorTokenNotFound: String {
            L10n.t("Token not found in server response.", "Token tidak ditemukan pada respons server.")
        }
        static var errorUnexpected: String {
            L10n.t("An unexpected error occurred.", "Terjadi kesalahan yang tidak terduga.")
        }
    }
}
