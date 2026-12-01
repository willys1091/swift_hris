extension L10n {
    enum Performance {
        static var title: String { L10n.t("Performance Review", "Penilaian Kinerja") }
        static var formTitle: String { L10n.t("Review Form", "Formulir Penilaian") }
        static var resultTitle: String { L10n.t("Review Result", "Hasil Penilaian") }

        static var tabTasks: String { L10n.t("Tasks", "Tugas") }
        static var tabResults: String { L10n.t("My Results", "Hasil Saya") }
        static func tabTasksCount(_ count: Int) -> String {
            L10n.t("Tasks (\(count))", "Tugas (\(count))")
        }
        static var filterTodo: String { L10n.t("To Fill In", "Perlu Diisi") }
        static var filterDone: String { L10n.t("Sent", "Terkirim") }

        static var emptyTodoTitle: String { L10n.t("All Caught Up", "Semua Sudah Diisi") }
        static var emptyTodoMessage: String {
            L10n.t(
                "You have no performance review forms to fill in.",
                "Tidak ada formulir penilaian yang perlu Anda isi."
            )
        }
        static var emptyDoneTitle: String { L10n.t("No Submitted Reviews", "Belum Ada Penilaian Terkirim") }
        static var emptyDoneMessage: String {
            L10n.t(
                "Reviews you have submitted will appear here.",
                "Penilaian yang sudah Anda kirim akan muncul di sini."
            )
        }
        static var emptyResultsTitle: String { L10n.t("No Results Yet", "Belum Ada Hasil") }
        static var emptyResultsMessage: String {
            L10n.t(
                "Your review results will appear here once HR publishes them.",
                "Hasil penilaian Anda akan muncul di sini setelah dipublikasikan HR."
            )
        }

        static var reviewee: String { L10n.t("Employee Reviewed", "Karyawan yang Dinilai") }
        static var reviewType: String { L10n.t("Review Type", "Jenis Penilaian") }
        static var level: String { L10n.t("Level", "Level") }
        static var period: String { L10n.t("Review Period", "Periode Penilaian") }
        static var deadline: String { L10n.t("Deadline", "Tenggat") }
        static var status: String { L10n.t("Status", "Status") }
        static func dueOn(_ date: String) -> String {
            L10n.t("Due \(date)", "Tenggat \(date)")
        }
        static func submittedOn(_ date: String) -> String {
            L10n.t("Sent \(date)", "Dikirim \(date)")
        }
        static func progressCount(_ answered: Int, _ total: Int) -> String {
            L10n.t("\(answered) of \(total) answered", "\(answered) dari \(total) terisi")
        }
        static func progressShort(_ answered: Int, _ total: Int) -> String {
            "\(answered)/\(total)"
        }

        static var scaleTitle: String { L10n.t("Rating Scale", "Skala Penilaian") }
        static var behaviorSection: String { L10n.t("Behavioral Competencies", "Kompetensi Perilaku") }
        static var kpiSection: String { L10n.t("Key Performance Indicators", "Indikator Kinerja") }
        static var behaviorComment: String { L10n.t("Competency Comments", "Komentar Perilaku") }
        static var kpiComment: String { L10n.t("Performance Comments", "Komentar Kinerja") }
        static var commentPlaceholder: String {
            L10n.t("Write your comments (optional)", "Tulis komentar Anda (opsional)")
        }
        static var noComment: String { L10n.t("No comments.", "Tidak ada komentar.") }

        static var saveDraft: String { L10n.t("Save Draft", "Simpan Draf") }
        static var submit: String { L10n.t("Submit", "Kirim") }
        static var submitConfirmTitle: String { L10n.t("Submit Review?", "Kirim Penilaian?") }
        static var submitConfirmMessage: String {
            L10n.t(
                "Once submitted, your answers can no longer be changed.",
                "Setelah dikirim, jawaban tidak bisa diubah lagi."
            )
        }
        static func missingAnswers(_ count: Int) -> String {
            L10n.t(
                "Please answer every item. \(count) item(s) are still empty.",
                "Mohon isi semua butir. Masih ada \(count) butir yang kosong."
            )
        }
        static var draftSaved: String { L10n.t("Draft saved.", "Draf tersimpan.") }
        static var submitSuccessTitle: String { L10n.t("Review Sent", "Penilaian Terkirim") }
        static var submitSuccessMessage: String {
            L10n.t(
                "Thank you, your performance review has been submitted.",
                "Terima kasih, penilaian kinerja Anda sudah terkirim."
            )
        }
        static var readOnlySubmitted: String {
            L10n.t(
                "This review has been submitted and can no longer be changed.",
                "Penilaian ini sudah dikirim dan tidak bisa diubah lagi."
            )
        }
        static var readOnlyClosed: String {
            L10n.t(
                "The review period has ended, so this form can no longer be changed.",
                "Masa penilaian sudah berakhir, jadi formulir ini tidak bisa diubah lagi."
            )
        }
        static var saveFailed: String { L10n.t("Failed to save the review.", "Gagal menyimpan penilaian.") }
        static var loadFailed: String { L10n.t("Failed to load data.", "Gagal memuat data.") }
        static var discardTitle: String { L10n.t("Discard changes?", "Buang perubahan?") }
        static var discardMessage: String {
            L10n.t(
                "Ratings and comments you have not saved will be lost.",
                "Nilai dan komentar yang belum disimpan akan hilang."
            )
        }
        static var discard: String { L10n.t("Discard", "Buang") }
        static func unexpectedError(_ detail: String) -> String {
            L10n.t("An unexpected error occurred: \(detail)", "Terjadi kesalahan tak terduga: \(detail)")
        }

        static func role(_ code: String, fallback: String?) -> String {
            switch code {
            case "self": Guide.pRoleLblSelf
            case "superior": Guide.pRoleLblSup
            case "peer": Guide.pRoleLblPeer
            case "subordinate": Guide.pRoleLblSub
            default: fallback ?? code
            }
        }

        static func taskStatus(_ code: String, fallback: String?) -> String {
            switch code {
            case "pending": L10n.t("Not started", "Belum diisi")
            case "draft": Guide.pStatusDraft
            case "submitted": Guide.pStatusSent
            default: fallback ?? code
            }
        }

        static func scale(_ value: Int, fallback: String?) -> String {
            switch value {
            case 1: L10n.t("Not Yet Good", "Belum Baik")
            case 2: L10n.t("Fair", "Cukup")
            case 3: L10n.t("Good", "Baik")
            case 4: L10n.t("Very Good", "Sangat Baik")
            default: fallback ?? "\(value)"
            }
        }

        static func classification(_ value: Int?, fallback: String?) -> String {
            switch value {
            case 1: L10n.t("Exceptional", "Luar Biasa")
            case 2: L10n.t("Exceeds Expectation", "Melampaui Harapan")
            case 3: L10n.t("Meets Expectation", "Memenuhi Harapan")
            case 4: L10n.t("Improvement Needed", "Perlu Perbaikan")
            case 5: L10n.t("Unsatisfactory", "Tidak Memuaskan")
            default: fallback ?? L10n.t("Not classified", "Belum diklasifikasi")
            }
        }

        static var finalScore: String { L10n.t("Final Score", "Nilai Akhir") }
        static var behaviorScore: String { L10n.t("Behavior", "Perilaku") }
        static var kpiScore: String { L10n.t("KPI", "KPI") }
        static var selfColumn: String { L10n.t("You", "Anda") }
        static var superiorColumn: String { L10n.t("Superior", "Atasan") }
        static var peerColumn: String { L10n.t("Peers", "Rekan") }
        static func peerCount(_ count: Int) -> String {
            L10n.t("Peers (\(count))", "Rekan (\(count))")
        }
        static func weight(_ value: String) -> String {
            L10n.t("Weight \(value)%", "Bobot \(value)%")
        }
        static var competencyColumn: String { L10n.t("Competency", "Kompetensi") }
        static var kpiColumn: String { L10n.t("Indicator", "Indikator") }

        static var employeeSection: String { L10n.t("Employee", "Karyawan") }
        static var employeeId: String { L10n.t("Employee ID", "ID Karyawan") }
        static var department: String { L10n.t("Department", "Departemen") }
        static var designation: String { L10n.t("Position", "Jabatan") }
        static var joinDate: String { L10n.t("Join Date", "Tanggal Bergabung") }
        static var superior: String { L10n.t("Superior", "Atasan") }

        static var raterSection: String { L10n.t("Scores by Reviewer", "Skor per Penilai") }
        static var competencySection: String { L10n.t("Competency Scores", "Skor Kompetensi") }
        static var kpiScoreSection: String { L10n.t("Performance Indicator Scores", "Skor Indikator Kinerja") }
        static var commentSection: String { L10n.t("Comments", "Komentar") }
        static var yourComments: String { L10n.t("Your Comments", "Komentar Anda") }
        static var superiorComments: String { L10n.t("Superior's Comments", "Komentar Atasan") }
        static var peerComments: String { L10n.t("Peer Comments (anonymous)", "Komentar Rekan (anonim)") }
        static var peerHiddenNotice: String {
            L10n.t(
                "Peer scores and comments are hidden to protect the anonymity of reviewers because fewer than three peers submitted their review.",
                "Rincian nilai rekan disembunyikan demi anonimitas karena kurang dari 3 rekan yang mengisi."
            )
        }
        static var developmentSection: String { L10n.t("Development", "Pengembangan") }
        static var developmentPlan: String { L10n.t("Development Plan", "Saran Pengembangan") }
        static var meetingDate: String { L10n.t("Performance Meeting", "Pertemuan Kinerja") }

        static var acknowledgeSection: String { L10n.t("Acknowledgement", "Konfirmasi") }
        static var acknowledgeButton: String { L10n.t("I Have Read This Result", "Saya Sudah Membaca Hasil Ini") }
        static var acknowledgeConfirmTitle: String { L10n.t("Confirm Acknowledgement", "Konfirmasi Membaca") }
        static var acknowledgeConfirmMessage: String {
            L10n.t(
                "Confirm that you have read this performance review result?",
                "Konfirmasi bahwa Anda sudah membaca hasil penilaian kinerja ini?"
            )
        }
        static var acknowledgeConfirm: String { L10n.t("Confirm", "Konfirmasi") }
        static var acknowledgeSuccess: String {
            L10n.t(
                "Thank you, your acknowledgement has been recorded.",
                "Terima kasih, konfirmasi Anda sudah tercatat."
            )
        }
        static var acknowledgeFailed: String {
            L10n.t("Failed to record your acknowledgement.", "Gagal mencatat konfirmasi Anda.")
        }
        static func acknowledgedOn(_ date: String) -> String {
            L10n.t("Acknowledged on \(date)", "Dikonfirmasi pada \(date)")
        }
        static var acknowledged: String { L10n.t("Acknowledged", "Sudah dikonfirmasi") }
        static var notAcknowledged: String { L10n.t("Not yet acknowledged", "Belum dikonfirmasi") }
        static var yourNote: String { L10n.t("Your note", "Catatan Anda") }
        static func publishedOn(_ date: String) -> String {
            L10n.t("Published \(date)", "Dipublikasikan \(date)")
        }

        static var moreInfo: String { L10n.t("More info", "Info lebih lanjut") }
        static var cycle: String { L10n.t("Review Cycle", "Siklus Penilaian") }
        static var statusLegend: String { L10n.t("Form status", "Status formulir") }
        static var you: String { L10n.t("You", "Anda") }
        static var rebalanced: String {
            L10n.t(
                "Weights are rebalanced because some reviews are missing.",
                "Bobot dinormalisasi ulang karena sebagian penilaian tidak ada."
            )
        }

        enum Tip {
            static var gScale: String {
                L10n.t(
                    "Score scale: 1 Not Yet Good, 2 Fair, 3 Good, 4 Very Good.",
                    "Skala nilai: 1 Belum Baik, 2 Cukup, 3 Baik, 4 Sangat Baik."
                )
            }
            static var gScale1: String {
                L10n.t(
                    "1 Not Yet Good: rarely shows this behavior or result; clearly needs improvement.",
                    "1 Belum Baik: jarang menunjukkan perilaku atau hasil ini; jelas perlu perbaikan."
                )
            }
            static var gScale2: String {
                L10n.t(
                    "2 Fair: shows it sometimes, but not yet consistently.",
                    "2 Cukup: kadang menunjukkannya, tetapi belum konsisten."
                )
            }
            static var gScale3: String {
                L10n.t(
                    "3 Good: shows it consistently, as expected for the position.",
                    "3 Baik: konsisten menunjukkannya, sesuai harapan untuk jabatannya."
                )
            }
            static var gScale4: String {
                L10n.t(
                    "4 Very Good: always shows it, goes beyond expectations and is an example for others.",
                    "4 Sangat Baik: selalu menunjukkannya, melampaui harapan, dan menjadi contoh bagi orang lain."
                )
            }
            static var gBehavior: String {
                L10n.t(
                    "Behavior competencies: basic traits that set a person apart in performance. Reviewed 360° by self, superior, peers and subordinates.",
                    "Kompetensi perilaku: karakteristik dasar yang membedakan kinerja seseorang. Dinilai 360° oleh diri, atasan, rekan, dan bawahan."
                )
            }
            static var gKpi: String {
                L10n.t(
                    "Key Performance Indicator: the sign that the employee reached the work target. Reviewed 180° by self and direct superior only.",
                    "Key Performance Indicator: tanda bahwa karyawan mencapai target kerjanya. Dinilai 180° oleh diri dan atasan langsung saja."
                )
            }
            static func gBhvScore(selfWeight: String, superiorWeight: String, peerWeight: String) -> String {
                L10n.t(
                    "Behavior score (BHV), 1 to 4: weighted competency average from self \(selfWeight)%, superior \(superiorWeight)% and peers \(peerWeight)%.",
                    "Nilai perilaku (BHV), 1 sampai 4: rata-rata kompetensi berbobot dari diri \(selfWeight)%, atasan \(superiorWeight)%, dan rekan \(peerWeight)%."
                )
            }
            static func gKpiScore(selfWeight: String, superiorWeight: String) -> String {
                L10n.t(
                    "KPI score, 1 to 4: self \(selfWeight)% and superior \(superiorWeight)%. Peers and subordinates do not score KPIs.",
                    "Nilai KPI, 1 sampai 4: diri \(selfWeight)% dan atasan \(superiorWeight)%. Rekan dan bawahan tidak menilai KPI."
                )
            }
            static func gFinal(behavior: String, kpi: String, multiplier: String, max: String) -> String {
                L10n.t(
                    "Final score = (behavior × \(behavior)% + KPI × \(kpi)%) × \(multiplier), maximum \(max). It decides the classification.",
                    "Nilai akhir = (perilaku × \(behavior)% + KPI × \(kpi)%) × \(multiplier), maksimal \(max). Nilai ini menentukan klasifikasi."
                )
            }
            static var gExact: String {
                L10n.t(
                    "Exact value used for the classification. The large number is rounded to 2 decimals.",
                    "Nilai persis yang dipakai untuk klasifikasi. Angka besar dibulatkan 2 desimal."
                )
            }
            static func gClass1(min: String) -> String {
                L10n.t("Exceptional: final score above \(min).", "Luar Biasa: nilai akhir di atas \(min).")
            }
            static func gClass2(min: String, max: String) -> String {
                L10n.t(
                    "Exceeds Expectation: final score from \(min) up to and including \(max).",
                    "Melampaui Harapan: nilai akhir \(min) sampai dengan \(max)."
                )
            }
            static func gClass3(min: String, max: String) -> String {
                L10n.t(
                    "Meets Expectation: final score from \(min) to below \(max).",
                    "Memenuhi Harapan: nilai akhir \(min) sampai di bawah \(max)."
                )
            }
            static func gClass4(min: String, max: String) -> String {
                L10n.t(
                    "Improvement Needed: final score from \(min) to below \(max).",
                    "Perlu Perbaikan: nilai akhir \(min) sampai di bawah \(max)."
                )
            }
            static func gClass5(max: String) -> String {
                L10n.t("Unsatisfactory: final score below \(max).", "Tidak Memuaskan: nilai akhir di bawah \(max).")
            }
            static var gWeightComp: String {
                L10n.t(
                    "Share of this competency in the behavior score. All competency weights in one form add up to 100%.",
                    "Porsi kompetensi ini dalam nilai perilaku. Total bobot semua kompetensi dalam satu form 100%."
                )
            }
            static var gPeriod: String {
                L10n.t(
                    "The work period being assessed, e.g. January to October. It is not the time for filling in forms.",
                    "Rentang kerja yang dinilai, mis. Januari sampai Oktober. Bukan waktu pengisian form."
                )
            }
            static var gWindow: String {
                L10n.t(
                    "When reviewers fill in their forms. Automatic reminders go out at 07:30, 3 days before and on the last day.",
                    "Waktu penilai mengisi form. Pengingat otomatis terkirim pukul 07:30, 3 hari sebelum dan pada hari terakhir."
                )
            }
            static var gLevel: String {
                L10n.t(
                    "Review form for the job level, e.g. L1 Line. It decides which behavior statements are scored.",
                    "Form penilaian untuk level jabatan, mis. L1 Line. Form menentukan pernyataan perilaku yang dinilai."
                )
            }
            static var g360: String {
                L10n.t(
                    "Behavior is reviewed 360° (self, superior, peers, subordinates). KPIs are reviewed 180° (self and superior).",
                    "Perilaku dinilai 360° (diri, atasan, rekan, bawahan). KPI dinilai 180° (diri dan atasan)."
                )
            }
            static var gStPending: String {
                L10n.t(
                    "Not started: nothing has been saved in this form yet.",
                    "Belum diisi: belum ada jawaban yang disimpan di form ini."
                )
            }
            static var gStDraft: String {
                L10n.t(
                    "Draft: saved but not sent. Drafts are not counted when the cycle closes.",
                    "Draf: tersimpan tetapi belum dikirim. Draf tidak dihitung saat siklus ditutup."
                )
            }
            static var gStSent: String {
                L10n.t(
                    "Sent: the form is locked and counted in the score.",
                    "Terkirim: form dikunci dan ikut dihitung dalam nilai."
                )
            }
            static func gAnon(count: Int) -> String {
                L10n.t(
                    "Peer scores and comments are hidden from the employee when fewer than \(count) colleagues responded.",
                    "Nilai dan komentar rekan disembunyikan dari karyawan bila kurang dari \(count) rekan yang mengisi."
                )
            }
            static var eBadge: String {
                L10n.t("Review forms you still need to fill in.", "Formulir penilaian yang masih harus Anda isi.")
            }
            static var eRoleSelf: String {
                L10n.t(
                    "You rate yourself. Answer honestly based on your work during the review period.",
                    "Anda menilai diri sendiri. Jawab jujur sesuai pekerjaan Anda selama periode penilaian."
                )
            }
            static var eRoleSup: String {
                L10n.t(
                    "You rate this employee as their direct superior, on behavior and KPIs. They will see your scores and comments.",
                    "Anda menilai karyawan ini sebagai atasan langsungnya, untuk perilaku dan KPI. Ia akan melihat nilai dan komentar Anda."
                )
            }
            static var eRolePeer: String {
                L10n.t(
                    "You rate a colleague on behavior only. They see the peer average and comments without your name; HR knows who rated.",
                    "Anda menilai rekan kerja, hanya perilaku. Ia melihat rata-rata dan komentar rekan tanpa nama Anda; HR tetap tahu penilainya."
                )
            }
            static var eRoleSub: String {
                L10n.t(
                    "You rate your superior as their subordinate, on behavior only. Your answers are combined with peers and shown without your name.",
                    "Anda menilai atasan sebagai bawahannya, hanya perilaku. Jawaban digabung dengan rekan dan ditampilkan tanpa nama Anda."
                )
            }
            static var eStPending: String {
                L10n.t(
                    "You have not saved any answers in this form yet.",
                    "Belum ada jawaban yang Anda simpan di formulir ini."
                )
            }
            static var eStDraft: String {
                L10n.t(
                    "Answers are saved but not sent yet. You can still change them until the deadline.",
                    "Jawaban sudah tersimpan tetapi belum dikirim. Masih bisa diubah sampai tenggat."
                )
            }
            static var eStSent: String {
                L10n.t(
                    "Sent and locked. Contact HR if something must be corrected.",
                    "Sudah dikirim dan terkunci. Hubungi HR bila ada yang perlu dikoreksi."
                )
            }
            static var eProgress: String {
                L10n.t(
                    "Statements you have scored out of all statements in this form.",
                    "Jumlah pernyataan yang sudah Anda nilai dari seluruh pernyataan di formulir ini."
                )
            }
            static var eDeadline: String {
                L10n.t(
                    "Last day to send your forms. After that HR may close the review and unsent forms can no longer be filled in.",
                    "Batas akhir mengirim formulir. Setelah itu HR dapat menutup penilaian dan formulir yang belum dikirim tidak bisa diisi."
                )
            }
            static var eSecBhv: String {
                L10n.t(
                    "Behavior statements for this level. Rated by self, superior, peers and subordinates.",
                    "Pernyataan perilaku untuk level ini. Dinilai oleh diri sendiri, atasan, rekan, dan bawahan."
                )
            }
            static var eSecKpi: String {
                L10n.t(
                    "Work result indicators (KPI). Only the employee and the direct superior rate these; peers do not.",
                    "Indikator hasil kerja (KPI). Hanya karyawan dan atasan langsung yang menilai; rekan tidak menilai bagian ini."
                )
            }
            static var eComp: String {
                L10n.t(
                    "Competency. Its statements are averaged into one competency score, then weighted into the behavior score.",
                    "Kompetensi. Nilai pernyataannya dirata-rata menjadi nilai kompetensi, lalu dibobot ke nilai perilaku."
                )
            }
            static var eCompCount: String {
                L10n.t("Statements scored in this competency.", "Pernyataan yang sudah dinilai di kompetensi ini.")
            }
            static var eCmtBhv: String {
                L10n.t(
                    "Optional. Give concrete examples of strengths or things to improve. The person you rate can read this.",
                    "Opsional. Beri contoh nyata kelebihan atau hal yang perlu diperbaiki. Orang yang Anda nilai dapat membacanya."
                )
            }
            static var eCmtBhvPeer: String {
                L10n.t(
                    "Optional. Shown to the person without your name, in random order with other peer comments.",
                    "Opsional. Ditampilkan kepada yang dinilai tanpa nama Anda, diacak bersama komentar rekan lain."
                )
            }
            static var eCmtKpi: String {
                L10n.t(
                    "Optional. Mention achievements or missed targets, with examples.",
                    "Opsional. Sebutkan pencapaian atau target yang belum tercapai, beserta contohnya."
                )
            }
            static var eBar: String {
                L10n.t(
                    "Statements scored so far. All must be scored before you can send.",
                    "Pernyataan yang sudah dinilai. Semua harus dinilai sebelum formulir bisa dikirim."
                )
            }
            static var eSaveDraft: String {
                L10n.t(
                    "Save without sending. You can continue later on any device until the deadline.",
                    "Simpan tanpa mengirim. Bisa dilanjutkan nanti di perangkat mana pun sampai tenggat."
                )
            }
            static var eSend: String {
                L10n.t(
                    "Send the form to HR. Every statement must be scored. After sending, answers cannot be changed.",
                    "Kirim formulir ke HR. Semua pernyataan harus dinilai. Setelah dikirim, jawaban tidak bisa diubah."
                )
            }
            static func eFinal(behavior: String, kpi: String, multiplier: String, max: String) -> String {
                L10n.t(
                    "Behavior \(behavior)% and KPI \(kpi)%, multiplied by \(multiplier), so the maximum is \(max). It decides your classification.",
                    "Perilaku \(behavior)% dan KPI \(kpi)%, dikali \(multiplier), sehingga maksimal \(max). Nilai ini menentukan klasifikasi Anda."
                )
            }
            static var eColSelf: String {
                L10n.t("Score from your own self review.", "Nilai dari penilaian diri Anda sendiri.")
            }
            static var eColSup: String {
                L10n.t("Score from your direct superior.", "Nilai dari atasan langsung Anda.")
            }
            static var eColPeer: String {
                L10n.t(
                    "Average from colleagues and subordinates who sent their form. Names are not shown.",
                    "Rata-rata dari rekan dan bawahan yang mengirim formulir. Nama tidak ditampilkan."
                )
            }
            static var ePeerNa: String { L10n.t("Peers do not rate KPIs.", "Rekan tidak menilai KPI.") }
            static func ePeerHidden(count: Int) -> String {
                L10n.t(
                    "Hidden because fewer than \(count) colleagues responded, to protect them. Their scores still count in your final score.",
                    "Disembunyikan karena kurang dari \(count) rekan yang mengisi, demi anonimitas. Nilainya tetap dihitung dalam nilai akhir."
                )
            }
            static var ePeerNone: String {
                L10n.t(
                    "No colleague sent a review. The peer share is moved to the self and superior scores.",
                    "Tidak ada rekan yang mengirim penilaian. Bobot rekan dialihkan ke nilai diri dan atasan."
                )
            }
            static var ePeerComments: String {
                L10n.t(
                    "Peer comments are shown without names and in random order.",
                    "Komentar rekan ditampilkan tanpa nama dan dalam urutan acak."
                )
            }
            static var eDevplan: String {
                L10n.t(
                    "Agreed in the performance meeting with your superior and HR. Discuss follow-up with your superior.",
                    "Disepakati dalam performance meeting bersama atasan dan HR. Bahas tindak lanjutnya dengan atasan Anda."
                )
            }
            static var eAck: String {
                L10n.t(
                    "Confirms you have read this result. It does not mean you agree; write any objection in the note.",
                    "Menyatakan Anda sudah membaca hasil ini, bukan berarti setuju. Tulis keberatan Anda di catatan."
                )
            }
            static var eAckNote: String {
                L10n.t(
                    "Optional, read by HR. Use it to respond to or disagree with the result. It cannot be edited after confirming.",
                    "Opsional, dibaca HR. Gunakan untuk menanggapi atau menyatakan tidak setuju. Tidak bisa diubah setelah konfirmasi."
                )
            }
        }

        enum Guide {
            static var pRoleLblSelf: String { L10n.t("Self Review", "Penilaian Diri") }
            static var pRoleLblSup: String { L10n.t("As Superior", "Sebagai Atasan") }
            static var pRoleLblPeer: String { L10n.t("As Peer", "Sebagai Rekan") }
            static var pRoleLblSub: String { L10n.t("As Subordinate", "Sebagai Bawahan") }
            static var pRoleSenSelf: String { L10n.t("You are reviewing yourself.", "Anda menilai diri sendiri.") }
            static func pRoleSenSup(name: String) -> String {
                L10n.t(
                    "You are reviewing \(name) as their direct superior.",
                    "Anda menilai \(name) sebagai atasan langsungnya."
                )
            }
            static func pRoleSenPeer(name: String) -> String {
                L10n.t("You are reviewing \(name) as a colleague.", "Anda menilai \(name) sebagai rekan kerja.")
            }
            static func pRoleSenSub(name: String) -> String {
                L10n.t("You are reviewing \(name) as their subordinate.", "Anda menilai \(name) sebagai bawahannya.")
            }
            static var pStatusDraft: String { L10n.t("In draft", "Draf") }
            static var pStatusSent: String { L10n.t("Sent", "Terkirim") }
            static func pDue(date: String, count: Int) -> String {
                L10n.t("\(date) (\(count) days left)", "\(date) (\(count) hari lagi)")
            }
            static func pDueToday(date: String) -> String { L10n.t("\(date) (last day)", "\(date) (hari terakhir)") }
            static var pDetails: String { L10n.t("Review details", "Detail penilaian") }
            static var pAnonBox: String {
                L10n.t(
                    "You rate behavior only. Your scores are combined with other colleagues and shown without your name. HR can still see who rated.",
                    "Anda hanya menilai perilaku. Nilai Anda digabung dengan rekan lain dan ditampilkan tanpa nama. HR tetap dapat melihat siapa penilainya."
                )
            }
            static var pNextEmpty: String { L10n.t("Next empty", "Ke yang kosong") }
            static func pLeft(count: Int) -> String { L10n.t("\(count) left", "\(count) belum") }
            static func pAutosaved(time: String) -> String {
                L10n.t("Saved automatically at \(time)", "Tersimpan otomatis pukul \(time)")
            }
            static var pAutosaveFail: String {
                L10n.t(
                    "Not saved yet. Check your connection; your answers are kept on this device.",
                    "Belum tersimpan. Periksa koneksi; jawaban Anda tetap disimpan di perangkat ini."
                )
            }
            static func pDraftSaved(answered: Int, total: Int, date: String) -> String {
                L10n.t(
                    "Draft saved. \(answered) of \(total) answered; continue any time before \(date).",
                    "Draf tersimpan. \(answered) dari \(total) terisi; lanjutkan kapan saja sebelum \(date)."
                )
            }
            static var pSentSelf: String {
                L10n.t(
                    "Your result will appear in My Results after HR closes the review and publishes it. You will get a notification.",
                    "Hasil Anda akan muncul di Hasil Saya setelah HR menutup penilaian dan mempublikasikannya. Anda akan menerima notifikasi."
                )
            }
            static func pSentOther(date: String) -> String {
                L10n.t(
                    "Thank you. HR will combine all reviews after \(date).",
                    "Terima kasih. HR akan merangkum semua penilaian setelah \(date)."
                )
            }
            static func pSentLeft(count: Int) -> String {
                L10n.t("\(count) forms left to fill in.", "Sisa \(count) formulir untuk diisi.")
            }
            static var pCtaStart: String { L10n.t("Start", "Mulai isi") }
            static var pCtaCont: String { L10n.t("Continue", "Lanjutkan") }
            static var pCtaView: String { L10n.t("View", "Lihat") }
            static func pCycleCount(done: Int, total: Int) -> String {
                L10n.t("\(done) of \(total) sent", "\(done) dari \(total) terkirim")
            }
            static func pHistory(count: Int) -> String { L10n.t("History (\(count))", "Riwayat (\(count))") }
            static func pScoreMax(score: String, max: String) -> String {
                L10n.t("\(score) / \(max)", "\(score) / \(max)")
            }
            static var pSelfMissing: String {
                L10n.t(
                    "You did not send your self review before it closed, so this part counts as 0.",
                    "Anda tidak mengirim penilaian diri sebelum ditutup, sehingga bagian ini dihitung 0."
                )
            }
            static var pSelfMissingRn: String {
                L10n.t(
                    "You did not send your self review, so your score uses the other reviews only.",
                    "Anda tidak mengirim penilaian diri, sehingga nilai Anda hanya dari penilaian lain."
                )
            }
            static var pSupMissing: String {
                L10n.t(
                    "Your superior did not send a review. Contact HR if you have questions about your score.",
                    "Atasan Anda tidak mengirim penilaian. Hubungi HR bila ada pertanyaan tentang nilai Anda."
                )
            }
            static var pAckHelp: String {
                L10n.t(
                    "This only confirms you have read the result, not that you agree. If you disagree, write your reasons in the note; HR will follow up.",
                    "Konfirmasi ini hanya menyatakan Anda sudah membaca, bukan setuju. Bila tidak setuju, tulis alasannya di catatan; HR akan menindaklanjuti."
                )
            }
            static var pAckNoteLbl: String { L10n.t("Note or objection for HR", "Catatan atau keberatan untuk HR") }
            static var pAckConfirm: String {
                L10n.t(
                    "The confirmation date will appear on your review form.",
                    "Tanggal konfirmasi akan tercantum di formulir penilaian Anda."
                )
            }
            static var pYourAnswers: String { L10n.t("Your answers", "Jawaban Anda") }
            static var hFillTitle: String { L10n.t("How to fill in", "Cara mengisi") }
            static var hFill1: String {
                L10n.t(
                    "Score every statement from 1 to 4 based on what you saw during the review period.",
                    "Beri nilai 1 sampai 4 untuk setiap pernyataan sesuai yang Anda amati selama periode penilaian."
                )
            }
            static var hFill2: String {
                L10n.t(
                    "Your answers are saved automatically as a draft. You can continue later.",
                    "Jawaban tersimpan otomatis sebagai draf. Anda bisa melanjutkannya nanti."
                )
            }
            static var hFill3: String {
                L10n.t(
                    "Send when every statement is scored. After sending, answers cannot be changed.",
                    "Kirim bila semua pernyataan sudah dinilai. Setelah dikirim, jawaban tidak bisa diubah."
                )
            }
            static var hReadTitle: String { L10n.t("How to read your result", "Cara membaca hasil Anda") }
            static func hReadExact(score: String) -> String {
                L10n.t("Your exact final score: \(score)", "Nilai akhir persis Anda: \(score)")
            }
            static var hReadClasses: String { L10n.t("Classifications", "Klasifikasi") }
            static var hReadYours: String { L10n.t("Your result", "Hasil Anda") }
        }
    }
}
