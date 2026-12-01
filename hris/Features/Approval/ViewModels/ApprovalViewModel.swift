import Foundation
import Observation
import SwiftUI

@MainActor
@Observable
final class ApprovalViewModel {
    private let api: ApiService
    private let storage: StorageService

    var isLoading = false
    var isDetailLoading = false
    var errorMessage: String?
    var allApprovals: [Approval] = []
    var approvalDetail: [String: Any]?
    var nextCursor: String?
    var hasMore = true
    /// Jumlah pengajuan yang menunggu persetujuan user ini - angka badge tab
    /// Approval. Diambil terpisah dari list karena list-nya berhalaman.
    var pendingCount = 0

    init(api: ApiService, storage: StorageService) {
        self.api = api
        self.storage = storage
    }

    func fetchApprovals(isRefresh: Bool = false, nextCursor cursor: String? = nil) async {
        if isLoading && !isRefresh { return }
        if !isRefresh && !hasMore { return }

        isLoading = true
        if isRefresh {
            errorMessage = nil
            hasMore = true
            nextCursor = nil
            allApprovals = []
            Task { await fetchPendingCount() }
        }
        defer { isLoading = false }

        var params: [String: Any] = ["limit": 10]
        if let cursor {
            params["cursor"] = cursor
        }

        do {
            let data = try await api.get("/my-approval", query: params)
            let parsed = try api.decode(ApprovalListResponse.self, from: data)

            if let meta = parsed.meta {
                nextCursor = meta.nextCursor
                hasMore = meta.hasMore ?? false
            } else {
                hasMore = false
            }

            if let payload = parsed.payload {
                if isRefresh {
                    allApprovals = payload
                } else {
                    let existingIds = Set(allApprovals.map(\.headerId))
                    let unique = payload.filter { !existingIds.contains($0.headerId) }
                    if unique.isEmpty && cursor != nil {
                        hasMore = false
                    } else {
                        allApprovals.append(contentsOf: unique)
                    }
                }
            } else if isRefresh {
                allApprovals = []
            }
        } catch let error as ApiError {
            errorMessage = error.errorDescription
        } catch {
            errorMessage = L10n.Approval.unexpectedError(error.localizedDescription)
        }
    }

    func fetchPendingCount() async {
        // Gagal diam-diam: badge cukup memakai angka terakhir, tidak perlu
        // mengganggu layar mana pun dengan pesan error.
        var count = await countFromEndpoint()
        if count == nil { count = await countFromList() }
        if let count { pendingCount = count }
    }

    private func countFromEndpoint() async -> Int? {
        guard let data = try? await api.get("/my-approval/count"),
              let json = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any]
        else { return nil }
        return (json["data"] as? [String: Any])?["count"] as? Int
    }

    /// Cadangan untuk server yang belum punya /my-approval/count. Satu halaman
    /// 100 item cukup: badge menampilkan "99+" di atas 99, jadi angka persisnya
    /// tidak diperlukan.
    private func countFromList() async -> Int? {
        guard let data = try? await api.get("/my-approval", query: ["limit": 100]),
              let parsed = try? api.decode(ApprovalListResponse.self, from: data)
        else { return nil }
        let count = parsed.payload?.count ?? 0
        return parsed.meta?.hasMore == true ? count + 1 : count
    }

    /// Teks badge tab Approval; nil menyembunyikan badge.
    var pendingBadge: Text? {
        guard pendingCount > 0 else { return nil }
        return Text(pendingCount > 99 ? "99+" : "\(pendingCount)")
    }

    func fetchApprovalDetail(modul: String, actId: Int) async {
        isDetailLoading = true
        errorMessage = nil
        approvalDetail = nil
        defer { isDetailLoading = false }

        do {
            let data = try await api.get("/my-approval/\(modul)/\(actId)")
            if let json = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] {
                approvalDetail = json["payload"] as? [String: Any]
                    ?? json["data"] as? [String: Any]
                    ?? json
            }
        } catch let error as ApiError {
            errorMessage = error.errorDescription
        } catch {
            errorMessage = L10n.Approval.unexpectedError(error.localizedDescription)
        }
    }

    func executeAction(modul: String, actId: Int, remarks: String? = nil) async -> Bool {
        isLoading = true
        errorMessage = nil

        do {
            try await api.post("/my-approval/\(modul)/\(actId)", body: ["remarks": remarks ?? ""])
            isLoading = false
            Task { await fetchApprovals(isRefresh: true) }
            return true
        } catch let error as ApiError {
            isLoading = false
            errorMessage = error.errorDescription
            return false
        } catch {
            isLoading = false
            errorMessage = L10n.Approval.unexpectedError(error.localizedDescription)
            return false
        }
    }

    func clearDetail() {
        approvalDetail = nil
        errorMessage = nil
    }
}
