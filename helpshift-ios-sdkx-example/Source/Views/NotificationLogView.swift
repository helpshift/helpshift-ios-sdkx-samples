//
//  NotificationLogView.swift
//  Falcon
//
//  Created by Arif Ashraf on 24/09/25.
//  Copyright © 2025 Helpshift. All rights reserved.
//

import SwiftUI

struct NotificationLogView: View {
    @ObservedObject var store = NotificationLogStore.shared

    var body: some View {
        List(store.logs) { log in
            NavigationLink(destination: NotificationDetailView(log: log)) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Origin = \(log.origin)")
                            .font(.subheadline).bold()
                        Text("Alert = \(log.alert ?? "-")")
                            .font(.subheadline)
                        Text("Time = \(Util.format(log.time))")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    Spacer()
                    Text(log.source)
                        .font(.caption)
                        .foregroundColor(.blue)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.blue.opacity(0.1))
                        .cornerRadius(6)
                }
                .padding(.vertical, 4)
            }
        }
        .navigationTitle("Push Logs")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                if !store.logs.isEmpty {
                    Button(action: store.clearPushLogs) {
                        Image(systemName: "trash")
                            .accessibilityLabel("Clear Logs")
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

struct NotificationDetailView: View {
    let log: NotificationLog

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                detailRow(title: "Origin", value: log.origin)
                detailRow(title: "Time", value: Util.format(log.time))
                detailRow(title: "App Name", value: log.appName)
                if let issueType = log.issueType {
                    detailRow(title: "Issue Type", value: issueType)
                }
                if let issueId = log.issueId {
                    detailRow(title: "Issue ID", value: issueId)
                }
                if let type = log.type {
                    detailRow(title: "Type", value: type)
                }
                if let analyticsId = log.analyticsId {
                    detailRow(title: "Analytics ID", value: analyticsId)
                }
                if let proactiveId = log.proactiveId {
                    detailRow(title: "Proactive ID", value: proactiveId)
                }
                if let payload = log.payload {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Payload:")
                            .font(.subheadline).bold()
                        ScrollView(.horizontal) {
                            Text(payload)
                                .font(.system(.footnote, design: .monospaced))
                                .padding(8)
                                .background(Color(.systemGray6))
                                .cornerRadius(8)
                        }
                    }
                }
            }
            .padding()
        }
        .navigationTitle("Notification Details")
    }

    private func detailRow(title: String, value: String) -> some View {
        HStack {
            Text("\(title):")
                .font(.subheadline).bold()
            Spacer()
            Text(value)
                .font(.subheadline)
                .multilineTextAlignment(.trailing)
        }
        .padding(.vertical, 2)
    }
}
