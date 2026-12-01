#if DEBUG
import Foundation

enum PerformanceSamples {
    static let tasksJSON = """
    {"code":200,"message":"Success","data":[
      {"id":12,"cycle":{"id":3,"name":"Penilaian Kinerja 2026","period_start":"2026-01-01","period_end":"2026-10-31","review_start":"2026-11-01","review_end":"2026-11-30","status":"open"},
       "role":"self","role_label":"Penilaian Diri","status":"draft","status_label":"Draf","can_edit":true,"has_kpi":true,
       "reviewee":{"id":45,"name":"Tono","employee_id":"EMP-001","department":"IT","designation":"Staff","photo":null},
       "level":{"code":"L1","name":"Line"},"progress":{"answered":5,"total":28},
       "submitted_at":null,"updated_at":"2026-11-02T10:00:00+07:00"},
      {"id":13,"cycle":{"id":3,"name":"Penilaian Kinerja 2026","period_start":"2026-01-01","period_end":"2026-10-31","review_start":"2026-11-01","review_end":"2026-11-30","status":"open"},
       "role":"superior","role_label":"Sebagai Atasan","status":"pending","status_label":"Belum diisi","can_edit":true,"has_kpi":true,
       "reviewee":{"id":46,"name":"Joko","employee_id":"EMP-002","department":"IT","designation":"Staff","photo":null},
       "level":{"code":"L1","name":"Line"},"progress":{"answered":0,"total":28},
       "submitted_at":null,"updated_at":"2026-11-01T08:00:00+07:00"},
      {"id":14,"cycle":{"id":3,"name":"Penilaian Kinerja 2026","period_start":"2026-01-01","period_end":"2026-10-31","review_start":"2026-11-01","review_end":"2026-11-30","status":"open"},
       "role":"peer","role_label":"Sebagai Rekan","status":"submitted","status_label":"Terkirim","can_edit":false,"has_kpi":false,
       "reviewee":{"id":47,"name":"Agus","employee_id":"EMP-003","department":"Finance","designation":"Supervisor","photo":"https://example.com/photo.jpg"},
       "level":{"code":"L2","name":"Supervisor"},"progress":{"answered":18,"total":18},
       "submitted_at":"2026-11-03T09:15:00+07:00","updated_at":"2026-11-03T09:15:00+07:00"},
      {"id":19,"cycle":{"id":3,"name":"Penilaian Kinerja 2026","period_start":"2026-01-01","period_end":"2026-10-31","review_start":"2026-11-01","review_end":"2026-11-30","status":"open"},
       "role":"subordinate","role_label":"Sebagai Bawahan","status":"pending","status_label":"Belum diisi","can_edit":true,"has_kpi":false,
       "reviewee":{"id":49,"name":"Karyawan C","employee_id":"EMP-005","department":"IT","designation":"Manager","photo":null},
       "level":{"code":"L3","name":"Manager"},"progress":{"answered":0,"total":24},
       "submitted_at":null,"updated_at":"2026-11-01T08:00:00+07:00"},
      {"id":8,"cycle":{"id":2,"name":"Penilaian Kinerja 2025","period_start":"2025-01-01","period_end":"2025-10-31","review_start":"2025-11-01","review_end":"2025-11-30","status":"closed"},
       "role":"self","role_label":"Penilaian Diri","status":"submitted","status_label":"Terkirim","can_edit":false,"has_kpi":true,
       "reviewee":{"id":45,"name":"Tono","employee_id":"EMP-001","department":"IT","designation":"Staff","photo":null},
       "level":{"code":"L1","name":"Line"},"progress":{"answered":28,"total":28},
       "submitted_at":"2025-11-20T09:15:00+07:00","updated_at":"2025-11-20T09:15:00+07:00"}
    ],"meta":{"pending_count":3}}
    """

    static let emptyTasksJSON = """
    {"code":200,"message":"No performance review tasks","data":[],"meta":{"pending_count":0}}
    """

    static let countJSON = """
    {"code":200,"message":"Success","data":{"count":3}}
    """

    static let taskDetailJSON = """
    {"code":200,"message":"Success","data":{
      "id":12,"cycle":{"id":3,"name":"Penilaian Kinerja 2026","period_start":"2026-01-01","period_end":"2026-10-31","review_start":"2026-11-01","review_end":"2026-11-30","status":"open"},
      "role":"self","role_label":"Penilaian Diri","status":"draft","status_label":"Draf","can_edit":true,"has_kpi":true,
      "reviewee":{"id":45,"name":"Tono","employee_id":"EMP-001","department":"IT","designation":"Staff","photo":null},
      "level":{"code":"L1","name":"Line"},"progress":{"answered":2,"total":8},
      "submitted_at":null,"updated_at":"2026-11-02T10:00:00+07:00",
      "scale":[{"value":1,"label":"Belum Baik"},{"value":2,"label":"Cukup"},{"value":3,"label":"Baik"},{"value":4,"label":"Sangat Baik"}],
      "behavior":{"competencies":[
        {"code":"RSL","name":"Resilience","description":"Ketangguhan: tetap positif dan bangkit saat menghadapi hambatan, tekanan, atau kegagalan dalam pekerjaan.","indicators":[{"code":"RSL-1","text":"Tetap tenang saat menghadapi tekanan pekerjaan."},{"code":"RSL-2","text":"Cepat bangkit setelah mengalami kegagalan."}]},
        {"code":"ACH","name":"Achievement","description":null,"indicators":[{"code":"ACH-1","text":"Menetapkan target kerja yang jelas."},{"code":"ACH-2","text":"Menyelesaikan pekerjaan tepat waktu."},{"code":"ACH-3","text":"Mencari cara kerja yang lebih efektif."},{"code":"ACH-4","text":"Bertanggung jawab atas hasil kerjanya."}]}
      ],"comment":null},
      "kpi":{"items":[
        {"code":"JK","name":"Pemahaman terhadap Pekerjaan","name_en":"Job Knowledge","description":null},
        {"code":"QW","name":"Kualitas Pekerjaan","name_en":"Quality of Work","description":"Ketelitian dan kerapian hasil kerja."}
      ],"comment":null},
      "scores":{"RSL-1":3,"JK":4}}}
    """

    static let peerTaskDetailJSON = """
    {"code":200,"message":"Success","data":{
      "id":15,"cycle":{"id":3,"name":"Penilaian Kinerja 2026","period_start":"2026-01-01","period_end":"2026-10-31","review_start":"2026-11-01","review_end":"2026-11-30","status":"open"},
      "role":"peer","role_label":"Sebagai Rekan","status":"pending","status_label":"Belum diisi","can_edit":true,"has_kpi":false,
      "reviewee":{"id":47,"name":"Agus","employee_id":"EMP-003","department":"Finance","designation":"Supervisor","photo":null},
      "level":{"code":"L2","name":"Supervisor"},"progress":{"answered":0,"total":2},
      "submitted_at":null,"updated_at":"2026-11-01T08:00:00+07:00",
      "scale":[{"value":1,"label":"Belum Baik"},{"value":2,"label":"Cukup"},{"value":3,"label":"Baik"},{"value":4,"label":"Sangat Baik"}],
      "behavior":{"competencies":[
        {"code":"TWC","name":"Teamwork","description":"   ","indicators":[{"code":"TWC-1","text":"Membantu rekan yang membutuhkan."},{"code":"TWC-2","text":"Berbagi informasi dengan tim."}]}
      ],"comment":null},
      "kpi":null,
      "scores":{}}}
    """

    static let looseTaskDetailJSON = """
    {"code":"200","message":"Success","data":{
      "id":"16","cycle":{"id":"3","name":"Penilaian Kinerja 2026","status":"closed"},
      "role":"subordinate","status":"submitted","can_edit":0,"has_kpi":"0",
      "reviewee":{"id":48,"name":"Rina"},"level":null,"progress":{"answered":"2","total":"2"},
      "submitted_at":"2026-11-04T11:00:00+07:00","updated_at":"2026-11-04T11:00:00+07:00",
      "scale":[],
      "behavior":{"competencies":[{"code":"CMT","name":"Commitment","indicators":[{"code":"CMT-1","text":"Hadir tepat waktu."},{"code":"CMT-2","text":"Menepati janji kerja."}]}],"comment":"Konsisten."},
      "scores":["ignored"]}}
    """

    static let completeTaskDetailJSON = """
    {"code":200,"message":"Success","data":{
      "id":18,"cycle":{"id":3,"name":"Penilaian Kinerja 2026","period_start":"2026-01-01","period_end":"2026-10-31","review_start":"2026-11-01","review_end":"2026-11-30","status":"open"},
      "role":"peer","role_label":"As Peer","status":"draft","status_label":"In draft","can_edit":true,"has_kpi":false,
      "reviewee":{"id":46,"name":"Karyawan B","employee_id":null,"department":"IT","designation":"Staff","photo":null},
      "level":{"code":"L1","name":"Line"},"progress":{"answered":2,"total":2},
      "submitted_at":null,"updated_at":"2026-11-03T09:00:00+07:00",
      "behavior":{"competencies":[{"code":"TWC","name":"Team Work & Collaboration","description":"Kerja sama: membantu rekan, berbagi informasi, dan menuntaskan keputusan tim.","indicators":[{"code":"TWC-1","text":"Membantu rekan yang kesulitan."},{"code":"TWC-2","text":"Berbagi informasi yang dibutuhkan tim."}]}],"comment":null},
      "kpi":null,"scores":{"TWC-1":3,"TWC-2":4}}}
    """

    static let looseScoresJSON = """
    {"code":200,"message":"Success","data":{"id":17,"role":"self","status":"draft","can_edit":true,
      "behavior":{"competencies":[],"comment":null},"kpi":{"items":[],"comment":null},
      "scores":{"RSL-1":"3","RSL-2":4.0,"JK":null}}}
    """

    static let resultsJSON = """
    {"code":200,"message":"Success","data":[
      {"id":7,"cycle":{"id":3,"name":"Penilaian Kinerja 2026","period_start":"2026-01-01","period_end":"2026-10-31","review_start":"2026-11-01","review_end":"2026-11-30","status":"finished"},
       "level":{"code":"L1","name":"Line"},"behavior_score":3.613,"kpi_score":3.87,"final_score":7.5344,
       "classification":1,"classification_label":"Luar Biasa","classification_color":"#1565C0",
       "published_at":"2026-12-10T09:00:00+07:00","acknowledged_at":null},
      {"id":5,"cycle":{"id":2,"name":"Penilaian Kinerja 2025","period_start":"2025-01-01","period_end":"2025-10-31","review_start":"2025-11-01","review_end":"2025-11-30","status":"finished"},
       "level":{"code":"L1","name":"Line"},"behavior_score":3.2815,"kpi_score":3.09,"final_score":6.3332,
       "classification":3,"classification_label":"Memenuhi Harapan","classification_color":"#00897B",
       "published_at":"2025-12-12T09:00:00+07:00","acknowledged_at":"2025-12-13T08:30:00+07:00","peer_hidden":1}
    ]}
    """

    static let resultDetailJSON = """
    {"code":200,"message":"Success","data":{
      "id":7,"cycle":{"id":3,"name":"Penilaian Kinerja 2026","period_start":"2026-01-01","period_end":"2026-10-31","review_start":"2026-11-01","review_end":"2026-11-30","status":"finished"},
      "level":{"code":"L1","name":"Line"},"behavior_score":3.613,"kpi_score":3.87,"final_score":7.5344,
      "classification":1,"classification_label":"Luar Biasa","classification_color":"#1565C0",
      "published_at":"2026-12-10T09:00:00+07:00","acknowledged_at":null,
      "employee":{"name":"Tono","employee_id":"EMP-001","department":"IT","designation":"Staff","join_date":"2023-01-02"},
      "superior":{"name":"Joko"},
      "summary":{"behavior_self":3.71,"behavior_superior":3.72,"behavior_peer":3.37,"peer_count":5,"kpi_self":3.8,"kpi_superior":3.9},
      "peer_hidden":false,
      "competencies":[
        {"code":"RSL","name":"Resilience","description":"Ketangguhan: tetap positif dan bangkit saat menghadapi hambatan, tekanan, atau kegagalan dalam pekerjaan.","weight":12,"self":3.5,"superior":3.0,"peer":3.25},
        {"code":"ACH","name":"Achievement","description":null,"weight":10,"self":4.0,"superior":3.75,"peer":null}
      ],
      "kpis":[{"code":"JK","name":"Pemahaman terhadap Pekerjaan","name_en":"Job Knowledge","self":4,"superior":3}],
      "comments":{"self_behavior":"Saya terus belajar.","self_kpi":null,"superior_behavior":"Pertahankan.","superior_kpi":null,"peers":["Sangat membantu tim.","Komunikasi bisa ditingkatkan."]},
      "development_plan":"Ikut pelatihan manajemen waktu.","meeting_date":"2026-12-05",
      "can_acknowledge":true,"acknowledge_note":null,
      "scoring":{"behavior_weights":{"self":20,"superior":50,"peer":30},"kpi_weights":{"self":30,"superior":70},
        "final_weights":{"behavior":40,"kpi":60},"multiplier":2,"max_score":8,
        "thresholds":{"exceptional":7.5,"exceeds":6.5,"meets":6.0,"improvement":5.0},
        "missing_rater_policy":"zero","min_anonymous_peers":3,
        "effective_weights":{"behavior":{"self":20,"superior":50,"peer":30},"kpi":{"self":30,"superior":70}}},
      "flags":[]}}
    """

    static let peerHiddenResultJSON = """
    {"code":200,"message":"Success","data":{
      "id":735,"cycle":{"id":163,"name":"Penilaian Kinerja 2026","period_start":"2026-01-01","period_end":"2026-10-31","review_start":"2026-10-13","review_end":"2026-10-27","status":"closed"},
      "level":{"code":"L1","name":"Line"},"behavior_score":2.482,"kpi_score":2.93,"final_score":5.5016,
      "classification":4,"classification_label":"Improvement Needed","classification_color":"#EF6C00",
      "published_at":"2026-10-13T10:52:46+07:00","acknowledged_at":null,
      "employee":{"name":"Karyawan A","employee_id":null,"department":"HRGA","designation":"Support","join_date":"2019-01-02"},
      "superior":{"name":"Karyawan D"},
      "summary":{"behavior_self":2.5,"behavior_superior":2.5,"behavior_peer":null,"peer_count":2,"kpi_self":3.0,"kpi_superior":2.9},
      "peer_hidden":true,
      "competencies":[
        {"code":"RSL","name":"Resilience","weight":12.0,"self":2.5,"superior":2.5,"peer":null},
        {"code":"CCT","name":"Critical Thinking","weight":10.0,"self":2.5,"superior":2.5,"peer":null}
      ],
      "kpis":[{"code":"JK","name":"Pemahaman terhadap Pekerjaan","name_en":"Job Knowledge","self":3,"superior":2}],
      "comments":{"self_behavior":"Komentar uji perilaku diri","self_kpi":"Komentar uji kinerja diri","superior_behavior":"Komentar uji atasan perilaku","superior_kpi":"Komentar uji atasan kinerja","peers":[]},
      "development_plan":null,"meeting_date":null,
      "can_acknowledge":true,"acknowledge_note":null,
      "scoring":{"behavior_weights":{"self":20.0,"superior":50.0,"peer":30.0},"kpi_weights":{"self":30.0,"superior":70.0},
        "final_weights":{"behavior":40.0,"kpi":60.0},"multiplier":2.0,"max_score":8.0,
        "thresholds":{"exceptional":7.5,"exceeds":6.5,"meets":6.0,"improvement":5.0},
        "missing_rater_policy":"zero","min_anonymous_peers":3,
        "effective_weights":{"behavior":{"self":20.0,"superior":50.0,"peer":30.0},"kpi":{"self":30.0,"superior":70.0}}},
      "flags":[]}}
    """

    static let incompleteResultJSON = """
    {"code":200,"message":"Success","data":{
      "id":9,"cycle":{"id":3,"name":"Penilaian Kinerja 2026","period_start":"2026-01-01","period_end":"2026-10-31","review_start":"2026-11-01","review_end":"2026-11-30","status":"closed"},
      "level":{"code":"L1","name":"Line"},"behavior_score":2.7816,"kpi_score":3.5605,"final_score":6.4965,
      "classification":3,"classification_label":"Memenuhi Harapan","classification_color":"#00897B",
      "published_at":"2026-12-10T09:00:00+07:00","acknowledged_at":null,
      "employee":{"name":"Karyawan B","employee_id":"EMP-004","department":"IT","designation":"Staff","join_date":"2024-03-01"},
      "superior":{"name":"Karyawan E"},
      "summary":{"behavior_self":null,"behavior_superior":3.894,"behavior_peer":null,"peer_count":0,"kpi_self":null,"kpi_superior":3.5605},
      "peer_hidden":false,
      "competencies":[
        {"code":"RSL","name":"Resilience","description":"Ketangguhan: tetap positif dan bangkit saat menghadapi hambatan, tekanan, atau kegagalan dalam pekerjaan.","weight":12,"self":null,"superior":4.0,"peer":null}
      ],
      "kpis":[{"code":"JK","name":"Pemahaman terhadap Pekerjaan","name_en":"Job Knowledge","self":null,"superior":4}],
      "comments":{"self_behavior":null,"self_kpi":null,"superior_behavior":"Pertahankan.","superior_kpi":null,"peers":[]},
      "development_plan":null,"meeting_date":null,
      "can_acknowledge":true,"acknowledge_note":null,
      "scoring":{"behavior_weights":{"self":20,"superior":50,"peer":30},"kpi_weights":{"self":30,"superior":70},
        "final_weights":{"behavior":40,"kpi":60},"multiplier":2,"max_score":8,
        "thresholds":{"exceptional":7.5,"exceeds":6.5,"meets":6,"improvement":5},
        "missing_rater_policy":"zero","min_anonymous_peers":3,
        "effective_weights":{"behavior":{"self":28.57,"superior":71.43,"peer":null},"kpi":{"self":30,"superior":70}}},
      "flags":["self_missing"]}}
    """

    static let renormalizedResultJSON = """
    {"code":200,"message":"Success","data":{
      "id":10,"cycle":{"id":3,"name":"Penilaian Kinerja 2026","status":"closed"},
      "level":{"code":"L1","name":"Line"},"behavior_score":"3.1","kpi_score":"3.2","final_score":"6.28",
      "classification":"3","classification_label":"Memenuhi Harapan","classification_color":"#00897B",
      "published_at":"2026-12-10T09:00:00+07:00","acknowledged_at":null,
      "summary":{"behavior_self":null,"behavior_superior":3.2,"behavior_peer":2.93,"peer_count":3,"kpi_self":null,"kpi_superior":3.2},
      "peer_hidden":false,"competencies":[],"kpis":[],
      "comments":{"peers":[]},
      "can_acknowledge":false,
      "scoring":{"behavior_weights":{"self":"20","superior":"50","peer":"30"},"kpi_weights":{"self":"30","superior":"70"},
        "final_weights":{"behavior":"40","kpi":"60"},"multiplier":"2",
        "thresholds":{"exceptional":7.5,"exceeds":6.5,"meets":6.0},
        "missing_rater_policy":"RENORMALIZE",
        "effective_weights":{"behavior":{"self":null,"superior":62.5,"peer":37.5},"kpi":{"self":null,"superior":100}}},
      "flags":["self_missing",null]}}
    """

    static let looseFlagsJSON = """
    [{"id":1,"peer_hidden":"true"},{"id":2,"peer_hidden":"false"},{"id":3,"peer_hidden":"0"},{"id":4,"peer_hidden":null},{"id":5}]
    """

    static let acknowledgedResultJSON = """
    {"code":200,"message":"Result acknowledged","data":{
      "id":5,"cycle":{"id":2,"name":"Penilaian Kinerja 2025","status":"finished"},
      "level":{"code":"L1","name":"Line"},"behavior_score":null,"kpi_score":"3.09","final_score":null,
      "classification":null,"classification_label":null,"classification_color":null,
      "published_at":"2025-12-12T09:00:00+07:00","acknowledged_at":"2025-12-13T08:30:00+07:00",
      "employee":{"name":"Tono","employee_id":"EMP-001","department":"IT","designation":"Staff","join_date":null},
      "superior":null,
      "summary":{"behavior_self":null,"behavior_superior":3.44,"behavior_peer":null,"peer_count":0,"kpi_self":null,"kpi_superior":3.0},
      "competencies":[],"kpis":[],
      "comments":{"self_behavior":null,"self_kpi":null,"superior_behavior":null,"superior_kpi":null,"peers":[]},
      "development_plan":null,"meeting_date":null,
      "can_acknowledge":false,"acknowledge_note":"Terima kasih."}}
    """

    static let uxTasksJSON = """
    {"code":200,"message":"Success","data":[{"id":4268,"cycle":{"id":188,"name":"[UJI-UX] B Siklus berjalan","period_start":"2026-01-01","period_end":"2026-10-31","review_start":"2026-10-08","review_end":"2026-10-19","status":"open"},"role":"peer","role_label":"As Peer","status":"pending","status_label":"Not started","can_edit":true,"has_kpi":false,"reviewee":{"id":25,"name":"Karyawan E","employee_id":null,"department":"HRGA","designation":"Support","photo":null},"level":{"code":"L1","name":"Line"},"progress":{"answered":0,"total":18},"submitted_at":null,"updated_at":"2026-10-13T23:06:05+07:00"},{"id":4266,"cycle":{"id":188,"name":"[UJI-UX] B Siklus berjalan","period_start":"2026-01-01","period_end":"2026-10-31","review_start":"2026-10-08","review_end":"2026-10-19","status":"open"},"role":"superior","role_label":"As Superior","status":"pending","status_label":"Not started","can_edit":true,"has_kpi":true,"reviewee":{"id":8,"name":"Karyawan C","employee_id":null,"department":"HRGA","designation":"Support","photo":null},"level":{"code":"L1","name":"Line"},"progress":{"answered":0,"total":28},"submitted_at":null,"updated_at":"2026-10-13T23:06:04+07:00"},{"id":4271,"cycle":{"id":188,"name":"[UJI-UX] B Siklus berjalan","period_start":"2026-01-01","period_end":"2026-10-31","review_start":"2026-10-08","review_end":"2026-10-19","status":"open"},"role":"subordinate","role_label":"As Subordinate","status":"pending","status_label":"Not started","can_edit":true,"has_kpi":false,"reviewee":{"id":12,"name":"Karyawan D","employee_id":null,"department":"HRGA","designation":"Staff","photo":null},"level":{"code":"L1","name":"Line"},"progress":{"answered":0,"total":18},"submitted_at":null,"updated_at":"2026-10-13T23:06:05+07:00"},{"id":4255,"cycle":{"id":188,"name":"[UJI-UX] B Siklus berjalan","period_start":"2026-01-01","period_end":"2026-10-31","review_start":"2026-10-08","review_end":"2026-10-19","status":"open"},"role":"self","role_label":"Self Review","status":"draft","status_label":"In draft","can_edit":true,"has_kpi":true,"reviewee":{"id":5,"name":"Karyawan A","employee_id":null,"department":"HRGA","designation":"Support","photo":null},"level":{"code":"L1","name":"Line"},"progress":{"answered":9,"total":28},"submitted_at":null,"updated_at":"2026-10-13T23:06:07+07:00"},{"id":4246,"cycle":{"id":186,"name":"[UJI-UX] B Rekan tersembunyi","period_start":"2024-01-01","period_end":"2024-10-31","review_start":"2024-11-01","review_end":"2024-11-30","status":"closed"},"role":"self","role_label":"Self Review","status":"submitted","status_label":"Sent","can_edit":false,"has_kpi":true,"reviewee":{"id":5,"name":"Karyawan A","employee_id":null,"department":"HRGA","designation":"Support","photo":null},"level":{"code":"L1","name":"Line"},"progress":{"answered":28,"total":28},"submitted_at":"2026-10-13T23:06:00+07:00","updated_at":"2026-10-13T23:06:00+07:00"},{"id":4240,"cycle":{"id":185,"name":"[UJI-UX] B Hasil lengkap","period_start":"2025-01-01","period_end":"2025-10-31","review_start":"2025-11-01","review_end":"2025-11-30","status":"closed"},"role":"self","role_label":"Self Review","status":"submitted","status_label":"Sent","can_edit":false,"has_kpi":true,"reviewee":{"id":5,"name":"Karyawan A","employee_id":null,"department":"HRGA","designation":"Support","photo":null},"level":{"code":"L1","name":"Line"},"progress":{"answered":28,"total":28},"submitted_at":"2026-10-13T23:05:57+07:00","updated_at":"2026-10-13T23:05:57+07:00"}],"meta":{"pending_count":4}}
    """

    static let uxSubordinateTaskJSON = """
    {"code":200,"message":"Success","data":{"id":4271,"cycle":{"id":188,"name":"[UJI-UX] B Siklus berjalan","period_start":"2026-01-01","period_end":"2026-10-31","review_start":"2026-10-08","review_end":"2026-10-19","status":"open"},"role":"subordinate","role_label":"As Subordinate","status":"pending","status_label":"Not started","can_edit":true,"has_kpi":false,"reviewee":{"id":12,"name":"Karyawan D","employee_id":null,"department":"HRGA","designation":"Staff","photo":null},"level":{"code":"L1","name":"Line"},"progress":{"answered":0,"total":18},"submitted_at":null,"updated_at":"2026-10-13T23:06:05+07:00","scale":[{"value":1,"label":"Not Yet Good"},{"value":2,"label":"Fair"},{"value":3,"label":"Good"},{"value":4,"label":"Very Good"}],"behavior":{"competencies":[{"code":"RSL","name":"Resilience","description":"Ketangguhan: tetap positif dan bangkit saat menghadapi hambatan, tekanan, atau kegagalan dalam pekerjaan.","indicators":[{"code":"RSL-1","text":"Melihat dan menyadari adanya potensi hambatan pekerjaan, tantangan, atau kesulitan, dan mengambil tindakan untuk tetap bersemangat atau menjaga optimisme."},{"code":"RSL-2","text":"Menunjukkan pemikiran positif dan optimisme tinggi dalam menyikapi hambatan, tantangan, atau kesulitan dalam pekerjaan"}]},{"code":"RFO","name":"Respect for Others","description":"Menghargai orang lain: mendengarkan secara aktif dan menghormati orang lain apa pun jabatannya.","indicators":[{"code":"RFO-1","text":"Secara aktif mendengarkan orang lain tanpa menyela atau menginterupsi"},{"code":"RFO-2","text":"Mengambil intisari dari penjelasan orang lain dan mengajukan pertanyaan untuk konfirmasi"}]}],"comment":null},"kpi":null,"scores":[]}}
    """

    static let uxSuperiorTaskJSON = """
    {"code":200,"message":"Success","data":{"id":4266,"cycle":{"id":188,"name":"[UJI-UX] B Siklus berjalan","period_start":"2026-01-01","period_end":"2026-10-31","review_start":"2026-10-08","review_end":"2026-10-19","status":"open"},"role":"superior","role_label":"As Superior","status":"pending","status_label":"Not started","can_edit":true,"has_kpi":true,"reviewee":{"id":8,"name":"Karyawan C","employee_id":null,"department":"HRGA","designation":"Support","photo":null},"level":{"code":"L1","name":"Line"},"progress":{"answered":0,"total":28},"submitted_at":null,"updated_at":"2026-10-13T23:06:04+07:00","scale":[{"value":1,"label":"Not Yet Good"},{"value":2,"label":"Fair"},{"value":3,"label":"Good"},{"value":4,"label":"Very Good"}],"behavior":{"competencies":[{"code":"RSL","name":"Resilience","description":"Ketangguhan: tetap positif dan bangkit saat menghadapi hambatan, tekanan, atau kegagalan dalam pekerjaan.","indicators":[{"code":"RSL-1","text":"Melihat dan menyadari adanya potensi hambatan pekerjaan, tantangan, atau kesulitan, dan mengambil tindakan untuk tetap bersemangat atau menjaga optimisme."},{"code":"RSL-2","text":"Menunjukkan pemikiran positif dan optimisme tinggi dalam menyikapi hambatan, tantangan, atau kesulitan dalam pekerjaan"}]},{"code":"RFO","name":"Respect for Others","description":"Menghargai orang lain: mendengarkan secara aktif dan menghormati orang lain apa pun jabatannya.","indicators":[{"code":"RFO-1","text":"Secara aktif mendengarkan orang lain tanpa menyela atau menginterupsi"},{"code":"RFO-2","text":"Mengambil intisari dari penjelasan orang lain dan mengajukan pertanyaan untuk konfirmasi"}]}],"comment":null},"kpi":{"items":[{"code":"JK","name":"Pemahaman terhadap Pekerjaan","name_en":"Job Knowledge","description":"Memahami tugas, prosedur, dan alat kerja jabatannya serta menerapkannya dengan benar."},{"code":"PRD","name":"Produktivitas","name_en":"Productivity","description":"Jumlah pekerjaan yang diselesaikan dibandingkan beban kerja atau target."},{"code":"SOW","name":"Kecepatan Kerja","name_en":"Speed of Work","description":"Menyelesaikan tugas tepat waktu atau lebih cepat tanpa menurunkan kualitas."}],"comment":null},"scores":[]}}
    """

    static let uxSelfMissingResultJSON = """
    {"code":200,"message":"Success","data":{"id":826,"cycle":{"id":187,"name":"[UJI-UX] B Diri tidak mengirim","period_start":"2023-01-01","period_end":"2023-10-31","review_start":"2023-11-01","review_end":"2023-11-30","status":"closed"},"level":{"code":"L1","name":"Line"},"behavior_score":2.588,"kpi_score":2.24,"final_score":4.7584,"classification":5,"classification_label":"Unsatisfactory","classification_color":"#C62828","published_at":"2026-10-13T23:06:03+07:00","acknowledged_at":null,"employee":{"name":"Karyawan A","employee_id":null,"department":"HRGA","designation":"Support","join_date":"2019-01-02"},"superior":{"name":"Karyawan D"},"summary":{"behavior_self":null,"behavior_superior":3.22,"behavior_peer":3.26,"peer_count":3,"kpi_self":null,"kpi_superior":3.2},"peer_hidden":false,"competencies":[{"code":"RSL","name":"Resilience","description":"Ketangguhan: tetap positif dan bangkit saat menghadapi hambatan, tekanan, atau kegagalan dalam pekerjaan.","weight":12.0,"self":null,"superior":3.0,"peer":3.3333},{"code":"RFO","name":"Respect for Others","description":"Menghargai orang lain: mendengarkan secara aktif dan menghormati orang lain apa pun jabatannya.","weight":12.0,"self":null,"superior":3.0,"peer":3.5},{"code":"FLX","name":"Flexibility","description":"Keluwesan: terbuka pada situasi dan sudut pandang baru, serta menyesuaikan cara kerja bila perlu.","weight":12.0,"self":null,"superior":3.5,"peer":3.1667}],"kpis":[{"code":"JK","name":"Pemahaman terhadap Pekerjaan","name_en":"Job Knowledge","self":null,"superior":3},{"code":"PRD","name":"Produktivitas","name_en":"Productivity","self":null,"superior":3},{"code":"SOW","name":"Kecepatan Kerja","name_en":"Speed of Work","self":null,"superior":4}],"comments":{"self_behavior":null,"self_kpi":null,"superior_behavior":"Komentar perilaku contoh.","superior_kpi":"Komentar KPI contoh.","peers":["Komentar rekan contoh 5.","Komentar rekan contoh 4.","Komentar rekan contoh 3."]},"development_plan":null,"meeting_date":null,"can_acknowledge":true,"acknowledge_note":null,"scoring":{"behavior_weights":{"self":20.0,"superior":50.0,"peer":30.0},"kpi_weights":{"self":30.0,"superior":70.0},"final_weights":{"behavior":40.0,"kpi":60.0},"multiplier":2.0,"max_score":8.0,"thresholds":{"exceptional":7.5,"exceeds":6.5,"meets":6.0,"improvement":5.0},"missing_rater_policy":"zero","min_anonymous_peers":3,"effective_weights":{"behavior":{"self":20.0,"superior":50.0,"peer":30.0},"kpi":{"self":30.0,"superior":70.0}}},"flags":["self_missing"]}}
    """

    static let uxPeerHiddenResultJSON = """
    {"code":200,"message":"Success","data":{"id":825,"cycle":{"id":186,"name":"[UJI-UX] B Rekan tersembunyi","period_start":"2024-01-01","period_end":"2024-10-31","review_start":"2024-11-01","review_end":"2024-11-30","status":"closed"},"level":{"code":"L1","name":"Line"},"behavior_score":3.211,"kpi_score":3.27,"final_score":6.4928,"classification":3,"classification_label":"Meets Expectation","classification_color":"#00897B","published_at":"2026-10-13T23:06:02+07:00","acknowledged_at":null,"employee":{"name":"Karyawan A","employee_id":null,"department":"HRGA","designation":"Support","join_date":"2019-01-02"},"superior":{"name":"Karyawan D"},"summary":{"behavior_self":3.28,"behavior_superior":3.16,"behavior_peer":null,"peer_count":2,"kpi_self":3.2,"kpi_superior":3.3},"peer_hidden":true,"competencies":[{"code":"RSL","name":"Resilience","description":"Ketangguhan: tetap positif dan bangkit saat menghadapi hambatan, tekanan, atau kegagalan dalam pekerjaan.","weight":12.0,"self":3.5,"superior":2.5,"peer":null},{"code":"RFO","name":"Respect for Others","description":"Menghargai orang lain: mendengarkan secara aktif dan menghormati orang lain apa pun jabatannya.","weight":12.0,"self":3.0,"superior":3.5,"peer":null},{"code":"FLX","name":"Flexibility","description":"Keluwesan: terbuka pada situasi dan sudut pandang baru, serta menyesuaikan cara kerja bila perlu.","weight":12.0,"self":3.0,"superior":3.5,"peer":null}],"kpis":[{"code":"JK","name":"Pemahaman terhadap Pekerjaan","name_en":"Job Knowledge","self":2,"superior":4},{"code":"PRD","name":"Produktivitas","name_en":"Productivity","self":4,"superior":3},{"code":"SOW","name":"Kecepatan Kerja","name_en":"Speed of Work","self":3,"superior":3}],"comments":{"self_behavior":"Komentar perilaku contoh.","self_kpi":"Komentar KPI contoh.","superior_behavior":"Komentar perilaku contoh.","superior_kpi":"Komentar KPI contoh.","peers":[]},"development_plan":null,"meeting_date":null,"can_acknowledge":true,"acknowledge_note":null,"scoring":{"behavior_weights":{"self":20.0,"superior":50.0,"peer":30.0},"kpi_weights":{"self":30.0,"superior":70.0},"final_weights":{"behavior":40.0,"kpi":60.0},"multiplier":2.0,"max_score":8.0,"thresholds":{"exceptional":7.5,"exceeds":6.5,"meets":6.0,"improvement":5.0},"missing_rater_policy":"zero","min_anonymous_peers":3,"effective_weights":{"behavior":{"self":20.0,"superior":50.0,"peer":30.0},"kpi":{"self":30.0,"superior":70.0}}},"flags":[]}}
    """
    static func decode<T: Decodable>(_ type: T.Type, _ json: String) -> T? {
        try? JSONDecoder().decode(T.self, from: Foundation.Data(json.utf8))
    }

    static var tasks: [PerformanceTask] {
        decode(PerformanceEnvelope<[PerformanceTask]>.self, tasksJSON)?.payload ?? []
    }

    static var taskDetail: PerformanceTaskDetail? {
        decode(PerformanceEnvelope<PerformanceTaskDetail>.self, taskDetailJSON)?.payload
    }

    static var peerTaskDetail: PerformanceTaskDetail? {
        decode(PerformanceEnvelope<PerformanceTaskDetail>.self, peerTaskDetailJSON)?.payload
    }

    static var submittedTaskDetail: PerformanceTaskDetail? {
        decode(PerformanceEnvelope<PerformanceTaskDetail>.self, looseTaskDetailJSON)?.payload
    }

    static var completeTaskDetail: PerformanceTaskDetail? {
        decode(PerformanceEnvelope<PerformanceTaskDetail>.self, completeTaskDetailJSON)?.payload
    }

    static var results: [PerformanceResult] {
        decode(PerformanceEnvelope<[PerformanceResult]>.self, resultsJSON)?.payload ?? []
    }

    static var resultDetail: PerformanceResultDetail? {
        decode(PerformanceEnvelope<PerformanceResultDetail>.self, resultDetailJSON)?.payload
    }

    static var peerHiddenResultDetail: PerformanceResultDetail? {
        decode(PerformanceEnvelope<PerformanceResultDetail>.self, peerHiddenResultJSON)?.payload
    }

    static var acknowledgedResultDetail: PerformanceResultDetail? {
        decode(PerformanceEnvelope<PerformanceResultDetail>.self, acknowledgedResultJSON)?.payload
    }

    static var incompleteResultDetail: PerformanceResultDetail? {
        decode(PerformanceEnvelope<PerformanceResultDetail>.self, incompleteResultJSON)?.payload
    }

    static var renormalizedResultDetail: PerformanceResultDetail? {
        decode(PerformanceEnvelope<PerformanceResultDetail>.self, renormalizedResultJSON)?.payload
    }

    static var uxTasks: [PerformanceTask] {
        decode(PerformanceEnvelope<[PerformanceTask]>.self, uxTasksJSON)?.payload ?? []
    }

    static var uxSubordinateTask: PerformanceTaskDetail? {
        decode(PerformanceEnvelope<PerformanceTaskDetail>.self, uxSubordinateTaskJSON)?.payload
    }

    static var uxSuperiorTask: PerformanceTaskDetail? {
        decode(PerformanceEnvelope<PerformanceTaskDetail>.self, uxSuperiorTaskJSON)?.payload
    }

    static var uxSelfMissingResult: PerformanceResultDetail? {
        decode(PerformanceEnvelope<PerformanceResultDetail>.self, uxSelfMissingResultJSON)?.payload
    }

    static var uxPeerHiddenResult: PerformanceResultDetail? {
        decode(PerformanceEnvelope<PerformanceResultDetail>.self, uxPeerHiddenResultJSON)?.payload
    }

    static func selfCheck() -> [String] {
        var failures: [String] = []
        func check(_ condition: Bool, _ label: String) {
            if !condition { failures.append(label) }
        }

        let taskList = decode(PerformanceEnvelope<[PerformanceTask]>.self, tasksJSON)
        check(taskList?.payload?.count == 5, "tasks.count")
        check(taskList?.pendingCount == 3, "tasks.meta.pending_count")
        let first = taskList?.payload?.first
        check(first?.id == 12, "task.id")
        check(first?.cycle?.reviewEnd == "2026-11-30", "task.cycle.review_end")
        check(first?.cycle?.isOpen == true, "task.cycle.isOpen")
        check(first?.role == "self" && first?.roleLabel == "Penilaian Diri", "task.role")
        check(first?.status == "draft" && first?.canEdit == true && first?.hasKpi == true, "task.flags")
        check(first?.reviewee?.employeeId == "EMP-001" && first?.reviewee?.photo == nil, "task.reviewee")
        check(first?.level?.code == "L1", "task.level")
        check(first?.progress?.answered == 5 && first?.progress?.total == 28, "task.progress")
        check(first?.submittedAt == nil && first?.updatedAt == "2026-11-02T10:00:00+07:00", "task.timestamps")
        let peer = taskList?.payload?.first { $0.id == 14 }
        check(peer?.isSubmitted == true && peer?.hasKpi == false && peer?.canEdit == false, "task.peer")
        check(peer?.roleLabel == "Sebagai Rekan", "task.peer.role_label")
        let history = taskList?.payload?.last
        check(history?.cycle?.isOpen == false && history?.cycle?.status == "closed", "task.history.cycle")
        check(history?.cycle?.periodEnd == "2025-10-31", "task.history.period_end")

        let empty = decode(PerformanceEnvelope<[PerformanceTask]>.self, emptyTasksJSON)
        check(empty?.payload?.isEmpty == true && empty?.pendingCount == 0, "tasks.empty")
        check(empty?.message == "No performance review tasks", "tasks.empty.message")

        let count = decode(PerformanceEnvelope<PerformanceCount>.self, countJSON)
        check(count?.payload?.count == 3, "tasks.count.data")

        let detail = taskDetail
        check(detail?.id == 12, "detail.id")
        check(detail?.scaleOptions.map(\.value) == [1, 2, 3, 4], "detail.scale")
        check(detail?.scale.last?.label == "Sangat Baik", "detail.scale.label")
        check(detail?.behavior.competencies.count == 2, "detail.behavior.count")
        check(detail?.behaviorCodes == ["RSL-1", "RSL-2", "ACH-1", "ACH-2", "ACH-3", "ACH-4"], "detail.behavior.codes")
        check(detail?.kpi?.items.count == 2 && detail?.kpi?.items.first?.nameEn == "Job Knowledge", "detail.kpi.items")
        check(detail?.kpi?.items.first?.description == nil && detail?.kpi?.items.last?.description != nil, "detail.kpi.description")
        check(detail?.kpiCodes == ["JK", "QW"], "detail.kpi.codes")
        check(detail?.requiredCodes.count == 8, "detail.required")
        check(detail?.scores == ["RSL-1": 3, "JK": 4], "detail.scores")
        check(detail?.behavior.competencies.first?.description?.hasPrefix("Ketangguhan:") == true, "detail.competency.description")
        check(detail?.behavior.competencies.last?.description == nil, "detail.competency.description.null")
        check(detail?.itemNumbers["RSL-1"] == 1 && detail?.itemNumbers["ACH-1"] == 3 && detail?.itemNumbers["QW"] == 8, "detail.numbers")
        check(detail?.missingCodes(in: ["RSL-1": 3, "JK": 4]) == ["RSL-2", "ACH-1", "ACH-2", "ACH-3", "ACH-4", "QW"], "detail.missing")
        if let detail {
            let filled: [String: Int] = ["RSL-1": 3, "JK": 4]
            var jumps: [String] = []
            var cursor: String?
            for _ in 0..<3 {
                cursor = detail.nextMissing(after: cursor, in: filled)
                jumps.append(cursor ?? "")
            }
            check(jumps == ["RSL-2", "ACH-1", "ACH-2"], "detail.nextMissing.sequence")
            check(detail.nextMissing(after: "QW", in: filled) == "RSL-2", "detail.nextMissing.wrap")
            let complete = Dictionary(uniqueKeysWithValues: detail.requiredCodes.map { ($0, 3) })
            check(detail.nextMissing(after: nil, in: complete) == nil, "detail.nextMissing.complete")
        }

        let peerDetail = peerTaskDetail
        check(peerDetail?.kpi == nil && peerDetail?.showsKpi == false, "peer.kpi.null")
        check(peerDetail?.scores.isEmpty == true, "peer.scores.empty_object")
        check(peerDetail?.requiredCodes == ["TWC-1", "TWC-2"], "peer.required")
        check(peerDetail?.behavior.competencies.first?.description == nil, "peer.competency.description.blank")

        let loose = submittedTaskDetail
        check(loose?.id == 16 && loose?.task.cycle?.isOpen == false, "loose.id")
        check(loose?.task.canEdit == false && loose?.task.hasKpi == false, "loose.flags")
        check(loose?.task.level == nil && loose?.task.roleLabel == nil, "loose.optional")
        check(loose?.task.progress?.answered == 2, "loose.progress")
        check(loose?.scale.isEmpty == true && loose?.scaleOptions.count == 4, "loose.scale.default")
        check(loose?.scores.isEmpty == true, "loose.scores.array")
        check(loose?.behavior.comment == "Konsisten.", "loose.comment")

        let looseScores = decode(PerformanceEnvelope<PerformanceTaskDetail>.self, looseScoresJSON)?.payload
        check(looseScores?.scores == ["RSL-1": 3, "RSL-2": 4], "loose.scores.values")
        check(looseScores?.showsKpi == false && looseScores?.kpiCodes.isEmpty == true, "loose.kpi.empty")

        let resultList = results
        check(resultList.count == 2, "results.count")
        let top = resultList.first
        check(top?.finalScore == 7.5344 && top?.behaviorScore == 3.613 && top?.kpiScore == 3.87, "result.scores")
        check(top?.classification == 1 && top?.classificationColor == "#1565C0", "result.classification")
        check(top?.isAcknowledged == false && resultList.last?.isAcknowledged == true, "result.acknowledged")
        check(top?.peerHidden == false && resultList.last?.peerHidden == true, "result.peer_hidden")

        let resultDetailValue = resultDetail
        check(resultDetailValue?.id == 7, "resultDetail.id")
        check(resultDetailValue?.employee?.joinDate == "2023-01-02", "resultDetail.employee")
        check(resultDetailValue?.superiorName == "Joko", "resultDetail.superior")
        check(resultDetailValue?.summary?.peerCount == 5 && resultDetailValue?.summary?.behaviorPeer == 3.37, "resultDetail.summary")
        check(resultDetailValue?.competencies.count == 2, "resultDetail.competencies")
        check(resultDetailValue?.competencies.first?.weight == 12 && resultDetailValue?.competencies.last?.peerScore == nil, "resultDetail.competency.values")
        check(resultDetailValue?.kpis.first?.selfScore == 4 && resultDetailValue?.kpis.first?.superiorScore == 3, "resultDetail.kpis")
        check(resultDetailValue?.comments.peers.count == 2 && resultDetailValue?.comments.selfKpi == nil, "resultDetail.comments")
        check(resultDetailValue?.meetingDate == "2026-12-05" && resultDetailValue?.developmentPlan != nil, "resultDetail.meeting")
        check(resultDetailValue?.canAcknowledge == true && resultDetailValue?.acknowledgeNote == nil, "resultDetail.acknowledge")
        check(resultDetailValue?.result.peerHidden == false, "resultDetail.peer_hidden.false")
        check(resultDetailValue?.competencies.first?.description?.hasPrefix("Ketangguhan:") == true, "resultDetail.competency.description")
        check(resultDetailValue?.competencies.last?.description == nil, "resultDetail.competency.description.null")
        let scoring = resultDetailValue?.scoring
        check(scoring?.maxScore == 8 && scoring?.multiplier == 2, "resultDetail.scoring.max")
        check(scoring?.behaviorWeight("superior") == 50 && scoring?.kpiWeight("self") == 30, "resultDetail.scoring.weights")
        check(scoring?.finalWeight("behavior") == 40 && scoring?.finalWeight("kpi") == 60, "resultDetail.scoring.final")
        check(scoring?.thresholds?.exceptional == 7.5 && scoring?.thresholds?.improvement == 5, "resultDetail.scoring.thresholds")
        check(scoring?.isRenormalize == false && scoring?.minAnonymousPeers == 3, "resultDetail.scoring.policy")
        check(scoring?.isRebalanced == false, "resultDetail.scoring.rebalanced.false")
        check(resultDetailValue?.flags.isEmpty == true && resultDetailValue?.selfMissing == false, "resultDetail.flags.empty")

        let hidden = peerHiddenResultDetail
        check(hidden?.id == 735 && hidden?.result.peerHidden == true, "peerHidden.flag")
        check(hidden?.summary?.peerCount == 2 && hidden?.summary?.behaviorPeer == nil, "peerHidden.summary")
        check(hidden?.summary?.behaviorSelf == 2.5 && hidden?.summary?.kpiSuperior == 2.9, "peerHidden.summary.others")
        check(hidden?.competencies.count == 2 && hidden?.competencies.allSatisfy { $0.peerScore == nil } == true, "peerHidden.competencies.peer")
        check(hidden?.competencies.first?.selfScore == 2.5, "peerHidden.competencies.self")
        check(hidden?.comments.peers.isEmpty == true && hidden?.comments.isEmpty == false, "peerHidden.comments")
        check(hidden?.employee?.employeeId == nil && hidden?.superiorName == "Karyawan D", "peerHidden.people")
        check(hidden?.result.finalScore == 5.5016 && hidden?.result.classification == 4, "peerHidden.scores")
        check(hidden?.scoring?.isRebalanced == false && hidden?.scoring?.maxScore == 8, "peerHidden.scoring")
        check(hidden?.scoring?.thresholds?.classification(for: 5.5016) == 4, "peerHidden.thresholds.class")

        let incomplete = incompleteResultDetail
        check(incomplete?.result.finalScore == 6.4965 && incomplete?.result.classification == 3, "incomplete.scores")
        check(incomplete?.scoring?.thresholds?.classification(for: 6.4965) == 3, "incomplete.thresholds.class")
        check(incomplete?.scoring?.thresholds?.classification(for: 6.5) == 2, "incomplete.thresholds.exceeds")
        check(incomplete?.scoring?.thresholds?.classification(for: 7.5) == 2, "incomplete.thresholds.exceptional.inclusive")
        check(incomplete?.scoring?.thresholds?.classification(for: 7.5001) == 1, "incomplete.thresholds.exceptional")
        check(incomplete?.scoring?.thresholds?.classification(for: 4.99) == 5, "incomplete.thresholds.unsatisfactory")
        check(incomplete?.selfMissing == true && incomplete?.superiorMissing == false, "incomplete.flags")
        check(incomplete?.scoring?.isRebalanced == true, "incomplete.rebalanced")
        check(incomplete?.scoring?.effectiveBehavior?["peer"] == nil && incomplete?.scoring?.effectiveBehavior?["self"] == 28.57, "incomplete.effective")
        check(incomplete?.summary?.peerCount == 0 && incomplete?.result.peerHidden == false, "incomplete.peers")

        let renormalized = renormalizedResultDetail
        check(renormalized?.result.finalScore == 6.28 && renormalized?.result.classification == 3, "renormalized.scores")
        check(renormalized?.scoring?.isRenormalize == true, "renormalized.policy")
        check(renormalized?.scoring?.maxScore == 8 && renormalized?.scoring?.minAnonymousPeers == 3, "renormalized.defaults")
        check(renormalized?.scoring?.thresholds == nil, "renormalized.thresholds.incomplete")
        check(renormalized?.scoring?.behaviorWeight("peer") == 30, "renormalized.weights.string")
        check(renormalized?.scoring?.isRebalanced == true, "renormalized.rebalanced")
        check(renormalized?.flags == ["self_missing"], "renormalized.flags.null")
        check(renormalized?.employee == nil && renormalized?.comments.isEmpty == true, "renormalized.optional")

        let looseFlags = decode([PerformanceResult].self, looseFlagsJSON)?.map(\.peerHidden)
        check(looseFlags == [true, false, false, false, false], "result.peer_hidden.loose")

        let acknowledged = acknowledgedResultDetail
        check(acknowledged?.superiorName == nil, "acknowledged.superior.null")
        check(acknowledged?.result.kpiScore == 3.09 && acknowledged?.result.finalScore == nil, "acknowledged.scores")
        check(acknowledged?.result.isAcknowledged == true && acknowledged?.canAcknowledge == false, "acknowledged.flags")
        check(acknowledged?.comments.isEmpty == true, "acknowledged.comments.empty")
        check(acknowledged?.acknowledgeNote == "Terima kasih.", "acknowledged.note")
        check(acknowledged?.result.peerHidden == false, "acknowledged.peer_hidden.missing")
        check(acknowledged?.scoring == nil && acknowledged?.flags.isEmpty == true, "acknowledged.scoring.legacy")

        let complete = completeTaskDetail
        check(complete?.task.canEdit == true && complete?.requiredCodes == ["TWC-1", "TWC-2"], "complete.required")
        check(complete.map { $0.missingCodes(in: $0.scores).isEmpty } == true, "complete.missing.none")
        check(complete.map { $0.nextMissing(after: nil, in: $0.scores) == nil } == true, "complete.nextMissing.none")

        let uxList = decode(PerformanceEnvelope<[PerformanceTask]>.self, uxTasksJSON)
        let uxTaskItems = uxList?.payload ?? []
        check(uxTaskItems.count == 6 && uxList?.pendingCount == 4, "ux.tasks.count")
        check(uxTaskItems.map(\.role) == ["peer", "superior", "subordinate", "self", "self", "self"], "ux.tasks.roles")
        check(uxTaskItems.map(\.status) == ["pending", "pending", "pending", "draft", "submitted", "submitted"], "ux.tasks.status")
        check(uxTaskItems.filter { $0.cycle?.isOpen == false }.count == 2, "ux.tasks.history")
        check(uxTaskItems.first?.roleLabel == "As Peer" && uxTaskItems.last?.statusLabel == "Sent", "ux.tasks.labels")
        check(uxTaskItems.first?.reviewee?.employeeId == nil && uxTaskItems.first?.reviewee?.photo == nil, "ux.tasks.reviewee")

        let uxSub = uxSubordinateTask
        check(uxSub?.id == 4271 && uxSub?.task.role == "subordinate", "ux.subordinate.role")
        check(uxSub?.kpi == nil && uxSub?.showsKpi == false && uxSub?.task.hasKpi == false, "ux.subordinate.kpi")
        check(uxSub?.scores.isEmpty == true && uxSub?.behavior.comment == nil, "ux.subordinate.scores")
        check(uxSub?.task.progress?.total == 18 && uxSub?.task.cycle?.reviewEnd == "2026-10-19", "ux.subordinate.progress")
        check(uxSub?.behavior.competencies.map(\.code) == ["RSL", "RFO"], "ux.subordinate.competencies")
        check(uxSub?.behavior.competencies.first?.description?.hasPrefix("Ketangguhan:") == true, "ux.subordinate.description")
        check(uxSub?.itemNumbers["RFO-1"] == 3 && uxSub?.requiredCodes.count == 4, "ux.subordinate.numbers")

        let uxSup = uxSuperiorTask
        check(uxSup?.task.role == "superior" && uxSup?.showsKpi == true, "ux.superior.kpi")
        check(uxSup?.kpi?.items.count == 3 && uxSup?.kpi?.items.allSatisfy { $0.description != nil } == true, "ux.superior.kpi.description")
        check(uxSup?.kpi?.items.first?.nameEn == "Job Knowledge" && uxSup?.kpiCodes == ["JK", "PRD", "SOW"], "ux.superior.kpi.codes")
        check(uxSup?.itemNumbers["JK"] == 5 && uxSup?.requiredCodes.count == 7, "ux.superior.numbers")

        let uxMissing = uxSelfMissingResult
        check(uxMissing?.id == 826 && uxMissing?.result.finalScore == 4.7584, "ux.selfMissing.score")
        check(uxMissing?.flags == ["self_missing"] && uxMissing?.selfMissing == true && uxMissing?.superiorMissing == false, "ux.selfMissing.flags")
        check(uxMissing?.scoring?.isRenormalize == false && uxMissing?.scoring?.isRebalanced == false, "ux.selfMissing.policy")
        check(uxMissing?.scoring?.maxScore == 8 && uxMissing?.scoring?.multiplier == 2, "ux.selfMissing.max")
        check(uxMissing?.scoring?.thresholds?.classification(for: 4.7584) == uxMissing?.result.classification, "ux.selfMissing.class")
        check(uxMissing?.summary?.behaviorSelf == nil && uxMissing?.summary?.peerCount == 3, "ux.selfMissing.summary")
        check(uxMissing?.kpis.first?.selfScore == nil && uxMissing?.kpis.first?.superiorScore == 3, "ux.selfMissing.kpis")
        check(uxMissing?.competencies.first?.peerScore == 3.3333 && uxMissing?.competencies.first?.description != nil, "ux.selfMissing.competencies")

        let uxHidden = uxPeerHiddenResult
        check(uxHidden?.result.peerHidden == true && uxHidden?.summary?.behaviorPeer == nil, "ux.peerHidden.flag")
        check(uxHidden?.summary?.peerCount == 2 && uxHidden?.comments.peers.isEmpty == true, "ux.peerHidden.peers")
        check(uxHidden?.competencies.allSatisfy { $0.peerScore == nil } == true, "ux.peerHidden.competencies")
        check(uxHidden?.scoring?.minAnonymousPeers == 3 && uxHidden?.scoring?.effectiveBehavior?["peer"] == 30, "ux.peerHidden.scoring")
        check(uxHidden?.scoring?.thresholds?.classification(for: 6.4928) == uxHidden?.result.classification, "ux.peerHidden.class")
        check(uxHidden?.flags.isEmpty == true && uxHidden?.canAcknowledge == true, "ux.peerHidden.flags")

        let body = PerformanceSaveRequest(action: "draft", scores: ["RSL-1": 3], behaviorComment: "", kpiComment: nil)
        let encoded = (try? JSONEncoder().encode(body)).flatMap {
            try? JSONSerialization.jsonObject(with: $0) as? [String: Any]
        }
        check(encoded?["action"] as? String == "draft", "request.action")
        check((encoded?["scores"] as? [String: Int]) == ["RSL-1": 3], "request.scores")
        check(encoded?["behavior_comment"] as? String == "", "request.behavior_comment")
        check(encoded?.keys.contains("kpi_comment") == false, "request.kpi_comment.omitted")

        return failures
    }
}
#endif
