extension L10n {
    enum AccountScreens {
        // MARK: - Profile

        static var profileTitle: String { L10n.t("Profile", "Profil") }
        static var personalInformation: String { L10n.t("Personal Information", "Informasi Pribadi") }
        static var jobInformation: String { L10n.t("Job Information", "Informasi Pekerjaan") }
        static var addressIdentity: String { L10n.t("Address & Identity", "Alamat & Identitas") }
        static var bankAccount: String { L10n.t("Bank Account", "Rekening Bank") }
        static var uniformBodyStats: String { L10n.t("Uniform & Body Stats", "Seragam & Data Tubuh") }
        static var emergencyContact: String { L10n.t("Emergency Contact", "Kontak Darurat") }
        static var email: String { L10n.t("Email", "Email") }
        static var phone: String { L10n.t("Phone", "Telepon") }
        static var birthDate: String { L10n.t("Birth Date", "Tanggal Lahir") }
        static var gender: String { L10n.t("Gender", "Jenis Kelamin") }
        static var bloodGroup: String { L10n.t("Blood Group", "Golongan Darah") }
        static var department: String { L10n.t("Department", "Departemen") }
        static var position: String { L10n.t("Position", "Jabatan") }
        static var joinDate: String { L10n.t("Join Date", "Tanggal Bergabung") }
        static var reportingTo: String { L10n.t("Reporting To", "Atasan Langsung") }
        static var address: String { L10n.t("Address", "Alamat") }
        static var bankName: String { L10n.t("Bank Name", "Nama Bank") }
        static var accountNumber: String { L10n.t("Account Number", "Nomor Rekening") }
        static var height: String { L10n.t("Height", "Tinggi") }
        static var weight: String { L10n.t("Weight", "Berat") }
        static var dress: String { L10n.t("Dress", "Baju") }
        static var pants: String { L10n.t("Pants", "Celana") }
        static var shoes: String { L10n.t("Shoes", "Sepatu") }
        static var blood: String { L10n.t("Blood", "Gol. Darah") }
        static var name: String { L10n.t("Name", "Nama") }
        static var relationship: String { L10n.t("Relationship", "Hubungan") }
        static var loadProfileFailed: String { L10n.t("Failed to load profile.", "Gagal memuat profil.") }
        static func unexpectedError(_ detail: String) -> String {
            L10n.t("Unexpected error: \(detail)", "Terjadi kesalahan tak terduga: \(detail)")
        }

        // MARK: - Change Password

        static var passwordSecurityHint: String {
            L10n.t(
                "For your account security, please choose a strong and unique password.",
                "Demi keamanan akun Anda, gunakan kata sandi yang kuat dan unik."
            )
        }
        static var currentPasswordLabel: String { L10n.t("Current Password *", "Kata Sandi Saat Ini *") }
        static var newPasswordLabel: String { L10n.t("New Password *", "Kata Sandi Baru *") }
        static var confirmPasswordLabel: String { L10n.t("Confirm New Password *", "Konfirmasi Kata Sandi Baru *") }
        static var passwordHelper: String { L10n.t("Must be at least 8 characters.", "Minimal 8 karakter.") }
        static var updatePassword: String { L10n.t("Update Password", "Perbarui Kata Sandi") }
        static var required: String { L10n.t("Required", "Wajib diisi") }
        static var passwordMinLength: String { L10n.t("Min 8 characters", "Minimal 8 karakter") }
        static var passwordsDoNotMatch: String { L10n.t("Passwords do not match", "Kata sandi tidak cocok") }
        static var passwordUpdated: String {
            L10n.t(
                "Password updated! Please login again.",
                "Kata sandi berhasil diperbarui! Silakan masuk kembali."
            )
        }
        static var passwordUpdateFailed: String {
            L10n.t("Failed to update password.", "Gagal memperbarui kata sandi.")
        }

        // MARK: - Contact Support

        static var contactSupportTitle: String { L10n.t("Contact Support", "Hubungi Dukungan") }
        static var contactInformation: String { L10n.t("Contact Information", "Informasi Kontak") }
        static var sendUsMessage: String { L10n.t("Send us a message", "Kirim pesan kepada kami") }
        static var messageSent: String { L10n.t("Message sent successfully!", "Pesan berhasil terkirim!") }
        static var message: String { L10n.t("Message", "Pesan") }
        static var nameHint: String { L10n.t("Enter your full name", "Masukkan nama lengkap Anda") }
        static var emailHint: String { L10n.t("Enter your email address", "Masukkan alamat email Anda") }
        static var messageHint: String { L10n.t("How can we help you?", "Apa yang bisa kami bantu?") }
        static var sendMessage: String { L10n.t("Send Message", "Kirim Pesan") }

        // MARK: - Legal (shared)

        static var privacyTitle: String { L10n.t("Privacy Policy", "Kebijakan Privasi") }
        static var legalLastUpdatedDate: String { L10n.t("January 1, 2025", "1 Januari 2025") }
        static func lastUpdated(_ date: String) -> String {
            L10n.t("Last updated: \(date)", "Terakhir diperbarui: \(date)")
        }

        // MARK: - Privacy Policy sections

        static var privacy1Title: String { L10n.t("1. Introduction", "1. Pendahuluan") }
        static var privacy1Body: String {
            L10n.t(
                "This Privacy Policy explains how our Human Resource Information System (\"HRIS\", \"the Application\", \"we\", \"us\", or \"our\") collects, uses, stores, and protects your personal information. By accessing or using the Application, you acknowledge that you have read, understood, and agree to be bound by the terms of this Privacy Policy.\n\nThis policy applies to all employees, contractors, and authorized users who access the Application through any device.",
                "Kebijakan Privasi ini menjelaskan bagaimana Sistem Informasi Sumber Daya Manusia kami (\"HRIS\", \"Aplikasi\", atau \"kami\") mengumpulkan, menggunakan, menyimpan, dan melindungi informasi pribadi Anda. Dengan mengakses atau menggunakan Aplikasi, Anda menyatakan telah membaca, memahami, dan setuju untuk terikat pada ketentuan Kebijakan Privasi ini.\n\nKebijakan ini berlaku bagi seluruh karyawan, kontraktor, dan pengguna resmi yang mengakses Aplikasi melalui perangkat apa pun."
            )
        }
        static var privacy2Title: String { L10n.t("2. Information We Collect", "2. Informasi yang Kami Kumpulkan") }
        static var privacy2Body: String {
            L10n.t(
                "We collect the following categories of personal information necessary for human resource management purposes:\n\n• Personal Identification: Full name, date of birth, gender, marital status, nationality, religion, and government-issued identification numbers (ID card, tax number, BPJS).\n\n• Contact Information: Email address, phone number, residential address, and emergency contact details.\n\n• Employment Information: Employee ID, job title, department, branch, employment status, join date, reporting structure, shift assignment, and contract details.\n\n• Financial Information: Bank account details, salary information, tax-related data, and reimbursement records.\n\n• Biometric and Location Data: Facial photographs (selfie) for attendance verification and GPS coordinates during clock-in and clock-out activities.\n\n• Device Information: Device type, operating system, application version, and IP address for security and troubleshooting purposes.\n\n• Activity Logs: Attendance records, leave requests, approval history, and other system usage data.",
                "Kami mengumpulkan kategori informasi pribadi berikut yang diperlukan untuk keperluan pengelolaan sumber daya manusia:\n\n• Identitas Pribadi: Nama lengkap, tanggal lahir, jenis kelamin, status perkawinan, kewarganegaraan, agama, dan nomor identitas resmi (KTP, NPWP, BPJS).\n\n• Informasi Kontak: Alamat email, nomor telepon, alamat tempat tinggal, dan detail kontak darurat.\n\n• Informasi Kepegawaian: ID karyawan, jabatan, departemen, cabang, status kepegawaian, tanggal bergabung, struktur pelaporan, penugasan shift, dan detail kontrak.\n\n• Informasi Keuangan: Detail rekening bank, informasi gaji, data terkait pajak, dan catatan penggantian biaya.\n\n• Data Biometrik dan Lokasi: Foto wajah (swafoto) untuk verifikasi absensi serta koordinat GPS saat absen masuk dan absen pulang.\n\n• Informasi Perangkat: Jenis perangkat, sistem operasi, versi aplikasi, dan alamat IP untuk keperluan keamanan dan pemecahan masalah.\n\n• Log Aktivitas: Catatan absensi, pengajuan cuti, riwayat persetujuan, dan data penggunaan sistem lainnya."
            )
        }
        static var privacy3Title: String { L10n.t("3. How We Use Your Information", "3. Cara Kami Menggunakan Informasi Anda") }
        static var privacy3Body: String {
            L10n.t(
                "Your personal information is used for the following legitimate business purposes:\n\n• Processing and managing attendance, leave, and work schedules.\n• Administering payroll, tax calculations, benefits, and reimbursement claims.\n• Verifying employee identity through photo-based attendance.\n• Generating HR reports and workforce analytics for organizational management.\n• Facilitating communication between employees, supervisors, and the HR department.\n• Ensuring compliance with applicable labor laws and regulatory requirements.\n• Maintaining the security and integrity of the Application and its data.\n• Providing technical support and resolving service-related issues.",
                "Informasi pribadi Anda digunakan untuk kepentingan bisnis yang sah sebagai berikut:\n\n• Memproses dan mengelola absensi, cuti, dan jadwal kerja.\n• Mengelola penggajian, perhitungan pajak, tunjangan, dan klaim penggantian biaya.\n• Memverifikasi identitas karyawan melalui absensi berbasis foto.\n• Menyusun laporan SDM dan analitik tenaga kerja untuk pengelolaan organisasi.\n• Memfasilitasi komunikasi antara karyawan, atasan, dan departemen HR.\n• Memastikan kepatuhan terhadap peraturan ketenagakerjaan dan ketentuan regulasi yang berlaku.\n• Menjaga keamanan dan integritas Aplikasi beserta datanya.\n• Menyediakan dukungan teknis dan menyelesaikan kendala layanan."
            )
        }
        static var privacy4Title: String { L10n.t("4. Legal Basis for Processing", "4. Dasar Hukum Pemrosesan") }
        static var privacy4Body: String {
            L10n.t(
                "We process your personal data based on one or more of the following legal grounds:\n\n• Contractual Necessity: Processing is necessary for the performance of your employment contract and related HR administration.\n• Legal Obligation: Processing is required to comply with applicable labor laws, tax regulations, social security requirements, and other legal obligations.\n• Legitimate Interest: Processing is necessary for the legitimate interests of the organization, such as workforce management, security, and operational efficiency.\n• Consent: Where required by law, we obtain your explicit consent before collecting or processing specific categories of personal data.",
                "Kami memproses data pribadi Anda berdasarkan satu atau lebih dasar hukum berikut:\n\n• Kebutuhan Kontraktual: Pemrosesan diperlukan untuk pelaksanaan kontrak kerja Anda dan administrasi HR terkait.\n• Kewajiban Hukum: Pemrosesan diwajibkan untuk mematuhi peraturan ketenagakerjaan, peraturan perpajakan, ketentuan jaminan sosial, dan kewajiban hukum lainnya yang berlaku.\n• Kepentingan Sah: Pemrosesan diperlukan untuk kepentingan sah organisasi, seperti pengelolaan tenaga kerja, keamanan, dan efisiensi operasional.\n• Persetujuan: Apabila diwajibkan oleh hukum, kami meminta persetujuan eksplisit Anda sebelum mengumpulkan atau memproses kategori data pribadi tertentu."
            )
        }
        static var privacy5Title: String { L10n.t("5. Data Sharing and Disclosure", "5. Pembagian dan Pengungkapan Data") }
        static var privacy5Body: String {
            L10n.t(
                "We do not sell, rent, or trade your personal information to third parties for marketing purposes. Your data may be shared with the following parties only as necessary:\n\n• Your Employer: HR administrators and authorized management personnel within your organization who require access to perform their duties.\n• Service Providers: Trusted third-party vendors who assist us in operating the Application, such as cloud hosting providers and payment processing services. These providers are contractually obligated to protect your data.\n• Government Authorities: When required by law, regulation, or valid legal process, such as tax reporting obligations or labor inspections.\n• Professional Advisors: Legal, accounting, or auditing professionals engaged to provide services to the organization.\n\nAll third parties who receive your data are required to maintain its confidentiality and are prohibited from using it for purposes beyond those specified.",
                "Kami tidak menjual, menyewakan, atau memperdagangkan informasi pribadi Anda kepada pihak ketiga untuk tujuan pemasaran. Data Anda hanya dapat dibagikan kepada pihak-pihak berikut sesuai kebutuhan:\n\n• Pemberi Kerja Anda: Administrator HR dan personel manajemen yang berwenang di organisasi Anda yang memerlukan akses untuk menjalankan tugasnya.\n• Penyedia Layanan: Vendor pihak ketiga tepercaya yang membantu kami mengoperasikan Aplikasi, seperti penyedia cloud hosting dan layanan pemrosesan pembayaran. Penyedia ini terikat kontrak untuk melindungi data Anda.\n• Instansi Pemerintah: Apabila diwajibkan oleh hukum, peraturan, atau proses hukum yang sah, seperti kewajiban pelaporan pajak atau pemeriksaan ketenagakerjaan.\n• Penasihat Profesional: Profesional hukum, akuntansi, atau audit yang ditunjuk untuk memberikan layanan kepada organisasi.\n\nSemua pihak ketiga yang menerima data Anda wajib menjaga kerahasiaannya dan dilarang menggunakannya untuk tujuan di luar yang telah ditentukan."
            )
        }
        static var privacy6Title: String { L10n.t("6. Data Security", "6. Keamanan Data") }
        static var privacy6Body: String {
            L10n.t(
                "We implement appropriate technical and organizational measures to protect your personal data against unauthorized access, alteration, disclosure, or destruction. These measures include:\n\n• Encryption of data in transit using SSL/TLS protocols.\n• Encryption of sensitive data at rest.\n• Role-based access controls to restrict data access to authorized personnel only.\n• Regular security assessments and vulnerability testing.\n• Secure authentication mechanisms including password hashing.\n• Automated session management and timeout policies.\n\nWhile we strive to protect your personal information, no method of electronic transmission or storage is completely secure. We cannot guarantee absolute security but are committed to promptly addressing any security incidents.",
                "Kami menerapkan langkah teknis dan organisasi yang memadai untuk melindungi data pribadi Anda dari akses, perubahan, pengungkapan, atau perusakan tanpa izin. Langkah-langkah tersebut meliputi:\n\n• Enkripsi data saat transit menggunakan protokol SSL/TLS.\n• Enkripsi data sensitif saat tersimpan.\n• Kontrol akses berbasis peran untuk membatasi akses data hanya kepada personel yang berwenang.\n• Penilaian keamanan dan pengujian kerentanan secara berkala.\n• Mekanisme autentikasi yang aman, termasuk hashing kata sandi.\n• Pengelolaan sesi otomatis dan kebijakan batas waktu sesi.\n\nMeskipun kami berupaya melindungi informasi pribadi Anda, tidak ada metode transmisi atau penyimpanan elektronik yang sepenuhnya aman. Kami tidak dapat menjamin keamanan absolut, namun berkomitmen untuk segera menangani setiap insiden keamanan."
            )
        }
        static var privacy7Title: String { L10n.t("7. Data Retention", "7. Retensi Data") }
        static var privacy7Body: String {
            L10n.t(
                "We retain your personal data for as long as necessary to fulfill the purposes for which it was collected, including:\n\n• For the duration of your active employment.\n• For a period required by applicable labor laws and tax regulations following the termination of your employment (typically up to 5 years, or as required by local law).\n• As necessary to resolve disputes, enforce agreements, or comply with legal obligations.\n\nUpon expiration of the applicable retention period, your personal data will be securely deleted or anonymized in accordance with our data retention policy.",
                "Kami menyimpan data pribadi Anda selama diperlukan untuk memenuhi tujuan pengumpulannya, termasuk:\n\n• Selama masa kerja aktif Anda.\n• Selama jangka waktu yang diwajibkan oleh peraturan ketenagakerjaan dan perpajakan yang berlaku setelah hubungan kerja Anda berakhir (umumnya hingga 5 tahun, atau sesuai ketentuan hukum setempat).\n• Sepanjang diperlukan untuk menyelesaikan sengketa, menegakkan perjanjian, atau memenuhi kewajiban hukum.\n\nSetelah masa retensi yang berlaku berakhir, data pribadi Anda akan dihapus secara aman atau dianonimkan sesuai kebijakan retensi data kami."
            )
        }
        static var privacy8Title: String { L10n.t("8. Your Rights", "8. Hak Anda") }
        static var privacy8Body: String {
            L10n.t(
                "Subject to applicable law, you have the following rights regarding your personal data:\n\n• Right of Access: You may request a copy of the personal data we hold about you.\n• Right to Rectification: You may request correction of inaccurate or incomplete data.\n• Right to Erasure: You may request deletion of your data where it is no longer necessary for its original purpose, subject to legal retention requirements.\n• Right to Restrict Processing: You may request that we limit the processing of your data in certain circumstances.\n• Right to Data Portability: You may request to receive your data in a structured, commonly used format.\n• Right to Withdraw Consent: Where processing is based on consent, you may withdraw your consent at any time.\n\nTo exercise any of these rights, please contact your HR administrator or use the Contact Support feature within the Application. We will respond to your request within the timeframe required by applicable law.",
                "Sesuai hukum yang berlaku, Anda memiliki hak-hak berikut atas data pribadi Anda:\n\n• Hak Akses: Anda dapat meminta salinan data pribadi Anda yang kami simpan.\n• Hak Perbaikan: Anda dapat meminta koreksi atas data yang tidak akurat atau tidak lengkap.\n• Hak Penghapusan: Anda dapat meminta penghapusan data apabila data tersebut tidak lagi diperlukan untuk tujuan awalnya, dengan tetap tunduk pada ketentuan retensi hukum.\n• Hak Pembatasan Pemrosesan: Anda dapat meminta kami membatasi pemrosesan data Anda dalam keadaan tertentu.\n• Hak Portabilitas Data: Anda dapat meminta untuk menerima data Anda dalam format terstruktur yang umum digunakan.\n• Hak Menarik Persetujuan: Apabila pemrosesan didasarkan pada persetujuan, Anda dapat menarik persetujuan tersebut kapan saja.\n\nUntuk menggunakan hak-hak tersebut, silakan hubungi administrator HR Anda atau gunakan fitur Hubungi Dukungan di dalam Aplikasi. Kami akan menanggapi permintaan Anda dalam jangka waktu yang diwajibkan oleh hukum yang berlaku."
            )
        }
        static var privacy9Title: String { L10n.t("9. Location and Biometric Data", "9. Data Lokasi dan Biometrik") }
        static var privacy9Body: String {
            L10n.t(
                "The Application may collect GPS location data and facial photographs during attendance recording. This data is collected solely for the purpose of verifying your physical presence at the workplace.\n\n• Location data is captured only at the time of clock-in and clock-out and is not continuously tracked.\n• Facial photographs are used exclusively for attendance verification and are not used for surveillance or any other purpose.\n• You will be prompted to grant device permissions before any location or camera data is accessed.\n\nIf your organization's policy requires mandatory selfie attendance, you will be informed accordingly. You may contact your HR department if you have concerns about this requirement.",
                "Aplikasi dapat mengumpulkan data lokasi GPS dan foto wajah saat pencatatan absensi. Data ini dikumpulkan semata-mata untuk memverifikasi kehadiran fisik Anda di tempat kerja.\n\n• Data lokasi hanya diambil pada saat absen masuk dan absen pulang, dan tidak dilacak secara terus-menerus.\n• Foto wajah digunakan secara eksklusif untuk verifikasi absensi dan tidak digunakan untuk pengawasan atau tujuan lain apa pun.\n• Anda akan diminta memberikan izin perangkat sebelum data lokasi atau kamera diakses.\n\nApabila kebijakan organisasi Anda mewajibkan absensi dengan swafoto, Anda akan diberi tahu sebelumnya. Anda dapat menghubungi departemen HR jika memiliki pertanyaan mengenai ketentuan ini."
            )
        }
        static var privacy10Title: String { L10n.t("10. Changes to This Policy", "10. Perubahan Kebijakan Ini") }
        static var privacy10Body: String {
            L10n.t(
                "We reserve the right to update or modify this Privacy Policy at any time. When changes are made, we will update the \"Last Updated\" date at the top of this policy and, where appropriate, notify you through the Application or via email.\n\nYour continued use of the Application after any modifications to this Privacy Policy constitutes your acceptance of the updated terms. We encourage you to review this policy periodically.",
                "Kami berhak memperbarui atau mengubah Kebijakan Privasi ini sewaktu-waktu. Apabila terjadi perubahan, kami akan memperbarui tanggal \"Terakhir diperbarui\" di bagian atas kebijakan ini dan, bila diperlukan, memberi tahu Anda melalui Aplikasi atau email.\n\nDengan tetap menggunakan Aplikasi setelah perubahan Kebijakan Privasi ini, Anda dianggap menerima ketentuan yang diperbarui. Kami menyarankan Anda meninjau kebijakan ini secara berkala."
            )
        }
        static var privacy11Title: String { L10n.t("11. Contact Us", "11. Hubungi Kami") }
        static var privacy11Body: String {
            L10n.t(
                "If you have any questions, concerns, or requests regarding this Privacy Policy or our data practices, please contact us through the Contact Support feature available in the Application, or reach out to your HR administrator.\n\nWe are committed to resolving any complaints or concerns regarding the use of your personal data in a fair and timely manner.",
                "Jika Anda memiliki pertanyaan, kekhawatiran, atau permintaan terkait Kebijakan Privasi ini atau praktik data kami, silakan hubungi kami melalui fitur Hubungi Dukungan yang tersedia di Aplikasi, atau hubungi administrator HR Anda.\n\nKami berkomitmen menyelesaikan setiap keluhan atau kekhawatiran terkait penggunaan data pribadi Anda secara adil dan tepat waktu."
            )
        }

        // MARK: - Terms & Conditions sections

        static var terms1Title: String { L10n.t("1. Acceptance of Terms", "1. Penerimaan Ketentuan") }
        static var terms1Body: String {
            L10n.t(
                "By downloading, installing, accessing, or using this Human Resource Information System application (\"HRIS\", \"the Application\", \"the Service\"), you agree to be bound by these Terms and Conditions (\"Terms\"). If you do not agree to these Terms, you must not access or use the Application.\n\nThese Terms constitute a legally binding agreement between you (\"User\", \"Employee\", \"you\") and the Application provider (\"Company\", \"we\", \"us\", \"our\"). Your access to the Application is provided through your employer and is subject to both these Terms and your organization's internal policies.",
                "Dengan mengunduh, memasang, mengakses, atau menggunakan aplikasi Sistem Informasi Sumber Daya Manusia ini (\"HRIS\", \"Aplikasi\", \"Layanan\"), Anda setuju untuk terikat pada Syarat dan Ketentuan ini (\"Ketentuan\"). Jika Anda tidak menyetujui Ketentuan ini, Anda tidak diperkenankan mengakses atau menggunakan Aplikasi.\n\nKetentuan ini merupakan perjanjian yang mengikat secara hukum antara Anda (\"Pengguna\", \"Karyawan\", \"Anda\") dan penyedia Aplikasi (\"Perusahaan\", \"kami\"). Akses Anda ke Aplikasi diberikan melalui pemberi kerja Anda dan tunduk pada Ketentuan ini serta kebijakan internal organisasi Anda."
            )
        }
        static var terms2Title: String { L10n.t("2. Eligibility and Account Registration", "2. Kelayakan dan Pendaftaran Akun") }
        static var terms2Body: String {
            L10n.t(
                "The Application is intended exclusively for authorized employees, contractors, and personnel of organizations that have subscribed to the Service. Access credentials are issued by your employer's HR administrator.\n\nBy using the Application, you represent and warrant that:\n\n• You are an authorized user designated by your employer.\n• All information you provide is accurate, complete, and current.\n• You are at least 18 years of age or the legal age of employment in your jurisdiction.\n• You have the authority to agree to these Terms on your own behalf.",
                "Aplikasi ini ditujukan secara eksklusif bagi karyawan, kontraktor, dan personel resmi dari organisasi yang berlangganan Layanan. Kredensial akses diterbitkan oleh administrator HR pemberi kerja Anda.\n\nDengan menggunakan Aplikasi, Anda menyatakan dan menjamin bahwa:\n\n• Anda adalah pengguna resmi yang ditunjuk oleh pemberi kerja Anda.\n• Seluruh informasi yang Anda berikan akurat, lengkap, dan terkini.\n• Anda berusia minimal 18 tahun atau telah mencapai usia kerja yang sah di wilayah hukum Anda.\n• Anda memiliki kewenangan untuk menyetujui Ketentuan ini atas nama Anda sendiri."
            )
        }
        static var terms3Title: String { L10n.t("3. User Account and Security", "3. Akun Pengguna dan Keamanan") }
        static var terms3Body: String {
            L10n.t(
                "You are responsible for maintaining the confidentiality and security of your account credentials, including your password. You agree to:\n\n• Not share your login credentials with any other person.\n• Not allow any other individual to access the Application using your account.\n• Immediately notify your HR administrator if you suspect any unauthorized access to or use of your account.\n• Use a strong password and change it periodically as recommended.\n\nYou acknowledge that you are fully responsible for all activities that occur under your account. The Company shall not be liable for any loss or damage arising from unauthorized use of your account due to your failure to safeguard your credentials.",
                "Anda bertanggung jawab menjaga kerahasiaan dan keamanan kredensial akun Anda, termasuk kata sandi. Anda setuju untuk:\n\n• Tidak membagikan kredensial login Anda kepada orang lain.\n• Tidak mengizinkan orang lain mengakses Aplikasi menggunakan akun Anda.\n• Segera memberi tahu administrator HR Anda jika Anda mencurigai adanya akses atau penggunaan akun tanpa izin.\n• Menggunakan kata sandi yang kuat dan menggantinya secara berkala sesuai anjuran.\n\nAnda mengakui bahwa Anda bertanggung jawab penuh atas seluruh aktivitas yang terjadi pada akun Anda. Perusahaan tidak bertanggung jawab atas kerugian atau kerusakan yang timbul akibat penggunaan akun tanpa izin karena kelalaian Anda dalam menjaga kredensial."
            )
        }
        static var terms4Title: String { L10n.t("4. Permitted Use", "4. Penggunaan yang Diizinkan") }
        static var terms4Body: String {
            L10n.t(
                "The Application is provided solely for legitimate human resource management purposes. You agree to use the Application only for its intended functions, including but not limited to:\n\n• Recording attendance (clock-in and clock-out).\n• Submitting and managing leave requests.\n• Viewing payslips and employment information.\n• Submitting reimbursement claims.\n• Communicating with HR and management through official channels.\n• Accessing company announcements and policies.",
                "Aplikasi disediakan semata-mata untuk keperluan pengelolaan sumber daya manusia yang sah. Anda setuju untuk menggunakan Aplikasi hanya sesuai fungsinya, termasuk namun tidak terbatas pada:\n\n• Mencatat absensi (absen masuk dan absen pulang).\n• Mengajukan dan mengelola pengajuan cuti.\n• Melihat slip gaji dan informasi kepegawaian.\n• Mengajukan klaim penggantian biaya.\n• Berkomunikasi dengan HR dan manajemen melalui saluran resmi.\n• Mengakses pengumuman dan kebijakan perusahaan."
            )
        }
        static var terms5Title: String { L10n.t("5. Prohibited Conduct", "5. Perilaku yang Dilarang") }
        static var terms5Body: String {
            L10n.t(
                "You agree not to engage in any of the following prohibited activities:\n\n• Providing false, misleading, or fraudulent information, including falsifying attendance records, location data, or selfie photographs.\n• Attempting to clock in or out on behalf of another employee.\n• Using any device, software, or technique to manipulate GPS coordinates, spoof location data, or bypass attendance verification mechanisms.\n• Attempting to gain unauthorized access to the Application, its servers, databases, or any connected systems.\n• Reverse engineering, decompiling, disassembling, or attempting to derive the source code of the Application.\n• Copying, modifying, distributing, or creating derivative works based on the Application or its content.\n• Using the Application for any purpose that violates applicable laws or regulations.\n• Introducing malicious software, viruses, or any harmful code into the Application.\n• Interfering with or disrupting the integrity or performance of the Application.\n\nViolation of these prohibitions may result in immediate suspension or termination of your access and may be subject to disciplinary action by your employer.",
                "Anda setuju untuk tidak melakukan aktivitas terlarang berikut:\n\n• Memberikan informasi palsu, menyesatkan, atau curang, termasuk memalsukan catatan absensi, data lokasi, atau swafoto.\n• Mencoba melakukan absen masuk atau absen pulang atas nama karyawan lain.\n• Menggunakan perangkat, perangkat lunak, atau teknik apa pun untuk memanipulasi koordinat GPS, memalsukan data lokasi, atau menerobos mekanisme verifikasi absensi.\n• Mencoba memperoleh akses tanpa izin ke Aplikasi, server, basis data, atau sistem apa pun yang terhubung.\n• Melakukan rekayasa balik, dekompilasi, pembongkaran, atau upaya memperoleh kode sumber Aplikasi.\n• Menyalin, memodifikasi, mendistribusikan, atau membuat karya turunan berdasarkan Aplikasi atau kontennya.\n• Menggunakan Aplikasi untuk tujuan apa pun yang melanggar hukum atau peraturan yang berlaku.\n• Memasukkan perangkat lunak berbahaya, virus, atau kode merugikan apa pun ke dalam Aplikasi.\n• Mengganggu atau merusak integritas maupun kinerja Aplikasi.\n\nPelanggaran terhadap larangan ini dapat mengakibatkan penangguhan atau penghentian akses Anda seketika dan dapat dikenai tindakan disiplin oleh pemberi kerja Anda."
            )
        }
        static var terms6Title: String { L10n.t("6. Attendance and Location Services", "6. Absensi dan Layanan Lokasi") }
        static var terms6Body: String {
            L10n.t(
                "The Application utilizes GPS location data and may require camera access for attendance verification purposes. By using the attendance features, you acknowledge and agree that:\n\n• Your geographic location will be captured at the time of clock-in and clock-out to verify your presence at the designated work location.\n• If selfie-based attendance is enabled by your employer, a facial photograph will be captured and stored as part of your attendance record.\n• Location tracking occurs only during the attendance recording process and does not involve continuous monitoring.\n• The accuracy of GPS data may vary depending on your device, network conditions, and environmental factors.\n• You must grant the necessary device permissions (location and camera) for the attendance features to function properly.",
                "Aplikasi menggunakan data lokasi GPS dan dapat memerlukan akses kamera untuk keperluan verifikasi absensi. Dengan menggunakan fitur absensi, Anda mengakui dan menyetujui bahwa:\n\n• Lokasi geografis Anda akan diambil pada saat absen masuk dan absen pulang untuk memverifikasi kehadiran Anda di lokasi kerja yang ditentukan.\n• Jika absensi berbasis swafoto diaktifkan oleh pemberi kerja Anda, foto wajah akan diambil dan disimpan sebagai bagian dari catatan absensi Anda.\n• Pelacakan lokasi hanya terjadi selama proses pencatatan absensi dan tidak melibatkan pemantauan terus-menerus.\n• Akurasi data GPS dapat bervariasi tergantung perangkat, kondisi jaringan, dan faktor lingkungan.\n• Anda harus memberikan izin perangkat yang diperlukan (lokasi dan kamera) agar fitur absensi berfungsi dengan baik."
            )
        }
        static var terms7Title: String { L10n.t("7. Intellectual Property", "7. Hak Kekayaan Intelektual") }
        static var terms7Body: String {
            L10n.t(
                "All intellectual property rights in and to the Application, including but not limited to the software, design, graphics, user interface, logos, trademarks, and all related documentation, are owned by the Company or its licensors.\n\nThese Terms do not grant you any right, title, or interest in the Application except for the limited, non-exclusive, non-transferable, and revocable license to use the Application in accordance with these Terms.\n\nAny feedback, suggestions, or ideas you provide regarding the Application may be used by the Company without any obligation or compensation to you.",
                "Seluruh hak kekayaan intelektual atas Aplikasi, termasuk namun tidak terbatas pada perangkat lunak, desain, grafik, antarmuka pengguna, logo, merek dagang, dan seluruh dokumentasi terkait, dimiliki oleh Perusahaan atau pemberi lisensinya.\n\nKetentuan ini tidak memberikan Anda hak, kepemilikan, atau kepentingan apa pun atas Aplikasi, kecuali lisensi terbatas, non-eksklusif, tidak dapat dialihkan, dan dapat dicabut untuk menggunakan Aplikasi sesuai Ketentuan ini.\n\nSetiap masukan, saran, atau ide yang Anda berikan terkait Aplikasi dapat digunakan oleh Perusahaan tanpa kewajiban atau kompensasi apa pun kepada Anda."
            )
        }
        static var terms8Title: String { L10n.t("8. Data Privacy", "8. Privasi Data") }
        static var terms8Body: String {
            L10n.t(
                "Your use of the Application is also governed by our Privacy Policy, which describes how we collect, use, store, and protect your personal information. By using the Application, you consent to the data practices described in the Privacy Policy.\n\nYour employer, as the data controller, determines the purposes and means of processing your personal data within the Application. We act as a data processor on behalf of your employer. For questions about how your employer handles your data, please contact your HR department.",
                "Penggunaan Aplikasi oleh Anda juga tunduk pada Kebijakan Privasi kami, yang menjelaskan cara kami mengumpulkan, menggunakan, menyimpan, dan melindungi informasi pribadi Anda. Dengan menggunakan Aplikasi, Anda menyetujui praktik data yang dijelaskan dalam Kebijakan Privasi.\n\nPemberi kerja Anda, selaku pengendali data, menentukan tujuan dan cara pemrosesan data pribadi Anda di dalam Aplikasi. Kami bertindak sebagai pemroses data atas nama pemberi kerja Anda. Untuk pertanyaan mengenai cara pemberi kerja Anda menangani data Anda, silakan hubungi departemen HR Anda."
            )
        }
        static var terms9Title: String { L10n.t("9. Service Availability and Modifications", "9. Ketersediaan dan Perubahan Layanan") }
        static var terms9Body: String {
            L10n.t(
                "We strive to maintain the availability and reliability of the Application but do not guarantee uninterrupted or error-free access. The Application may be temporarily unavailable due to:\n\n• Scheduled maintenance and system updates.\n• Technical failures, server outages, or network disruptions.\n• Force majeure events beyond our reasonable control.\n\nWe reserve the right to modify, update, or discontinue any feature or functionality of the Application at any time, with or without prior notice. We will make reasonable efforts to notify users of significant changes in advance.",
                "Kami berupaya menjaga ketersediaan dan keandalan Aplikasi, namun tidak menjamin akses yang bebas gangguan atau bebas kesalahan. Aplikasi dapat tidak tersedia untuk sementara karena:\n\n• Pemeliharaan terjadwal dan pembaruan sistem.\n• Gangguan teknis, kegagalan server, atau gangguan jaringan.\n• Keadaan kahar (force majeure) di luar kendali wajar kami.\n\nKami berhak mengubah, memperbarui, atau menghentikan fitur atau fungsi Aplikasi kapan saja, dengan atau tanpa pemberitahuan sebelumnya. Kami akan berupaya sewajarnya untuk memberi tahu pengguna mengenai perubahan penting terlebih dahulu."
            )
        }
        static var terms10Title: String { L10n.t("10. Disclaimer of Warranties", "10. Penafian Jaminan") }
        static var terms10Body: String {
            L10n.t(
                "The Application is provided on an \"AS IS\" and \"AS AVAILABLE\" basis, without warranties of any kind, whether express, implied, or statutory. To the fullest extent permitted by applicable law, we disclaim all warranties, including but not limited to:\n\n• Implied warranties of merchantability, fitness for a particular purpose, and non-infringement.\n• Warranties regarding the accuracy, reliability, or completeness of any content or data.\n• Warranties that the Application will meet your specific requirements or expectations.\n• Warranties that the Application will be secure, error-free, or free from viruses or other harmful components.",
                "Aplikasi disediakan atas dasar \"SEBAGAIMANA ADANYA\" dan \"SEBAGAIMANA TERSEDIA\", tanpa jaminan dalam bentuk apa pun, baik tersurat, tersirat, maupun berdasarkan undang-undang. Sejauh diizinkan oleh hukum yang berlaku, kami menafikan seluruh jaminan, termasuk namun tidak terbatas pada:\n\n• Jaminan tersirat mengenai kelayakan jual, kesesuaian untuk tujuan tertentu, dan tanpa pelanggaran.\n• Jaminan mengenai keakuratan, keandalan, atau kelengkapan konten atau data apa pun.\n• Jaminan bahwa Aplikasi akan memenuhi kebutuhan atau harapan khusus Anda.\n• Jaminan bahwa Aplikasi akan aman, bebas kesalahan, atau bebas dari virus maupun komponen berbahaya lainnya."
            )
        }
        static var terms11Title: String { L10n.t("11. Limitation of Liability", "11. Batasan Tanggung Jawab") }
        static var terms11Body: String {
            L10n.t(
                "To the maximum extent permitted by applicable law, the Company, its directors, officers, employees, affiliates, and agents shall not be liable for any indirect, incidental, special, consequential, or punitive damages, including but not limited to loss of profits, data, goodwill, or other intangible losses, arising out of or in connection with:\n\n• Your use of or inability to use the Application.\n• Any unauthorized access to or alteration of your data.\n• Any errors, inaccuracies, or omissions in the Application's content or functionality.\n• Any interruption or cessation of the Service.\n\nIn no event shall our total aggregate liability exceed the amount paid by your employer for the Service during the twelve (12) months preceding the claim.",
                "Sejauh diizinkan oleh hukum yang berlaku, Perusahaan beserta direktur, pejabat, karyawan, afiliasi, dan agennya tidak bertanggung jawab atas kerugian tidak langsung, insidental, khusus, konsekuensial, atau bersifat hukuman, termasuk namun tidak terbatas pada kehilangan keuntungan, data, reputasi, atau kerugian tak berwujud lainnya, yang timbul dari atau berkaitan dengan:\n\n• Penggunaan atau ketidakmampuan Anda menggunakan Aplikasi.\n• Akses tanpa izin terhadap data Anda atau perubahan atasnya.\n• Kesalahan, ketidakakuratan, atau kelalaian dalam konten atau fungsi Aplikasi.\n• Gangguan atau penghentian Layanan.\n\nDalam keadaan apa pun, total keseluruhan tanggung jawab kami tidak akan melebihi jumlah yang dibayarkan oleh pemberi kerja Anda untuk Layanan selama dua belas (12) bulan sebelum klaim diajukan."
            )
        }
        static var terms12Title: String { L10n.t("12. Indemnification", "12. Ganti Rugi") }
        static var terms12Body: String {
            L10n.t(
                "You agree to indemnify, defend, and hold harmless the Company and its officers, directors, employees, and agents from and against any and all claims, damages, losses, liabilities, costs, and expenses (including reasonable legal fees) arising out of or related to:\n\n• Your violation of these Terms.\n• Your misuse of the Application.\n• Your violation of any applicable law or regulation.\n• Any fraudulent or inaccurate information you submit through the Application.",
                "Anda setuju untuk mengganti rugi, membela, dan membebaskan Perusahaan beserta pejabat, direktur, karyawan, dan agennya dari segala klaim, kerugian, kerusakan, tanggung jawab, biaya, dan pengeluaran (termasuk biaya hukum yang wajar) yang timbul dari atau berkaitan dengan:\n\n• Pelanggaran Anda terhadap Ketentuan ini.\n• Penyalahgunaan Aplikasi oleh Anda.\n• Pelanggaran Anda terhadap hukum atau peraturan yang berlaku.\n• Informasi curang atau tidak akurat yang Anda kirimkan melalui Aplikasi."
            )
        }
        static var terms13Title: String { L10n.t("13. Termination", "13. Pengakhiran") }
        static var terms13Body: String {
            L10n.t(
                "Your access to the Application may be suspended or terminated under the following circumstances:\n\n• Termination of your employment with your employer.\n• Violation of these Terms or your organization's policies.\n• Request by your employer's HR administrator.\n• Discontinuation of the Service by the Company.\n\nUpon termination, your right to access and use the Application will cease immediately. Provisions of these Terms that by their nature should survive termination shall remain in effect, including but not limited to intellectual property rights, disclaimers, limitations of liability, and indemnification obligations.",
                "Akses Anda ke Aplikasi dapat ditangguhkan atau dihentikan dalam keadaan berikut:\n\n• Berakhirnya hubungan kerja Anda dengan pemberi kerja.\n• Pelanggaran terhadap Ketentuan ini atau kebijakan organisasi Anda.\n• Permintaan dari administrator HR pemberi kerja Anda.\n• Penghentian Layanan oleh Perusahaan.\n\nSetelah pengakhiran, hak Anda untuk mengakses dan menggunakan Aplikasi akan berakhir seketika. Ketentuan yang menurut sifatnya tetap berlaku setelah pengakhiran akan tetap berlaku, termasuk namun tidak terbatas pada hak kekayaan intelektual, penafian, batasan tanggung jawab, dan kewajiban ganti rugi."
            )
        }
        static var terms14Title: String { L10n.t("14. Governing Law and Dispute Resolution", "14. Hukum yang Berlaku dan Penyelesaian Sengketa") }
        static var terms14Body: String {
            L10n.t(
                "These Terms shall be governed by and construed in accordance with the laws of the Republic of Indonesia, without regard to its conflict of law principles.\n\nAny dispute arising out of or in connection with these Terms shall first be resolved through good-faith negotiation between the parties. If a resolution cannot be reached within thirty (30) days, the dispute shall be submitted to the competent courts in the jurisdiction where the Company is registered.",
                "Ketentuan ini diatur dan ditafsirkan sesuai dengan hukum Republik Indonesia, tanpa memperhatikan prinsip pertentangan hukumnya.\n\nSetiap sengketa yang timbul dari atau berkaitan dengan Ketentuan ini terlebih dahulu akan diselesaikan melalui musyawarah dengan iktikad baik antara para pihak. Apabila penyelesaian tidak tercapai dalam tiga puluh (30) hari, sengketa akan diajukan ke pengadilan yang berwenang di wilayah hukum tempat Perusahaan terdaftar."
            )
        }
        static var terms15Title: String { L10n.t("15. Amendments", "15. Perubahan Ketentuan") }
        static var terms15Body: String {
            L10n.t(
                "We reserve the right to modify or update these Terms at any time. When changes are made, we will update the \"Last Updated\" date displayed at the top of these Terms. For material changes, we will provide notice through the Application or via email at least thirty (30) days prior to the effective date.\n\nYour continued use of the Application following the posting of revised Terms constitutes your acceptance of such changes. If you do not agree to the updated Terms, you must discontinue use of the Application.",
                "Kami berhak mengubah atau memperbarui Ketentuan ini sewaktu-waktu. Apabila terjadi perubahan, kami akan memperbarui tanggal \"Terakhir diperbarui\" yang tertera di bagian atas Ketentuan ini. Untuk perubahan yang bersifat material, kami akan memberikan pemberitahuan melalui Aplikasi atau email setidaknya tiga puluh (30) hari sebelum tanggal berlakunya.\n\nDengan tetap menggunakan Aplikasi setelah Ketentuan yang direvisi dipublikasikan, Anda dianggap menerima perubahan tersebut. Jika Anda tidak menyetujui Ketentuan yang diperbarui, Anda harus berhenti menggunakan Aplikasi."
            )
        }
        static var terms16Title: String { L10n.t("16. Severability", "16. Keterpisahan") }
        static var terms16Body: String {
            L10n.t(
                "If any provision of these Terms is found to be invalid, illegal, or unenforceable by a court of competent jurisdiction, the remaining provisions shall continue in full force and effect. The invalid or unenforceable provision shall be modified to the minimum extent necessary to make it valid and enforceable while preserving its original intent.",
                "Apabila ada ketentuan dalam Ketentuan ini yang dinyatakan tidak sah, melanggar hukum, atau tidak dapat diberlakukan oleh pengadilan yang berwenang, ketentuan lainnya tetap berlaku sepenuhnya. Ketentuan yang tidak sah atau tidak dapat diberlakukan tersebut akan diubah seminimal mungkin agar menjadi sah dan dapat diberlakukan dengan tetap mempertahankan maksud aslinya."
            )
        }
        static var terms17Title: String { L10n.t("17. Entire Agreement", "17. Keseluruhan Perjanjian") }
        static var terms17Body: String {
            L10n.t(
                "These Terms, together with the Privacy Policy and any other agreements or policies referenced herein, constitute the entire agreement between you and the Company with respect to your use of the Application. These Terms supersede all prior or contemporaneous communications, proposals, and agreements, whether oral or written, relating to the subject matter hereof.",
                "Ketentuan ini, bersama dengan Kebijakan Privasi dan perjanjian atau kebijakan lain yang dirujuk di dalamnya, merupakan keseluruhan perjanjian antara Anda dan Perusahaan sehubungan dengan penggunaan Aplikasi oleh Anda. Ketentuan ini menggantikan seluruh komunikasi, proposal, dan perjanjian sebelumnya atau yang berlaku bersamaan, baik lisan maupun tertulis, terkait pokok bahasan ini."
            )
        }
        static var terms18Title: String { L10n.t("18. Contact Information", "18. Informasi Kontak") }
        static var terms18Body: String {
            L10n.t(
                "If you have any questions, concerns, or feedback regarding these Terms and Conditions, please contact us through the Contact Support feature available within the Application, or reach out to your HR administrator.\n\nWe value your input and are committed to addressing any inquiries in a timely and professional manner.",
                "Jika Anda memiliki pertanyaan, kekhawatiran, atau masukan mengenai Syarat dan Ketentuan ini, silakan hubungi kami melalui fitur Hubungi Dukungan yang tersedia di dalam Aplikasi, atau hubungi administrator HR Anda.\n\nKami menghargai masukan Anda dan berkomitmen menanggapi setiap pertanyaan secara tepat waktu dan profesional."
            )
        }
    }
}
