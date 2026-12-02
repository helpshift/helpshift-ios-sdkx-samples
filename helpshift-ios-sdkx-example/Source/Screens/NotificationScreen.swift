//
//  NotificationScreen.swift
//  Falcon
//
//  Created by Arif Ashraf on 25/06/26.
//  Copyright © 2026 Helpshift. All rights reserved.
//

import SwiftUI

struct NotificationScreen: View {
    @StateObject private var notificationStore = NotificationLogStore.shared
    @State private var selectedNotification: NotificationLog?
    @StateObject private var eventManager = EventManager.shared
    @State private var selectedEvent: EventMessage?
    @ScaledMetric private var sectionHeight: CGFloat = 200

    var body: some View {
        List {
            Section {
                ScrollView {
                    LazyVStack {
                        ForEach(notificationStore.logs) { log in
                            Button { selectedNotification = log } label: {
                                NotificationRow(log: log)
                            }
                            .buttonStyle(.plain)
                            Divider()
                        }
                    }
                }
                .frame(height: sectionHeight)
            } header: {
                SectionHeader(
                    title: "Notifications",
                    subtitle: "Push Notifications",
                    systemImage: "bell.fill"
                )
            }
            Section {
                ScrollView {
                    LazyVStack {
                        ForEach(eventManager.messages) { event in
                            Button { selectedEvent = event } label: {
                                EventRow(event: event)
                            }
                            .buttonStyle(.plain)
                            Divider()
                        }
                    }
                }
                .frame(height: sectionHeight)
            } header: {
                SectionHeader(
                    title: "Events",
                    subtitle: "Events from Helpshift",
                    systemImage: "calendar.badge.clock"
                )
            }
        }
        .navigationTitle("Notifications & Events")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $selectedNotification) { log in
            NotificationDetailSheet(log: log)
        }
        .sheet(item: $selectedEvent) { event in
            EventDetailSheet(event: event)
        }
    }
}

private struct SectionHeader: View {
    let title: String
    let subtitle: String
    let systemImage: String

    var body: some View {
        Label {
            VStack(alignment: .leading) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(.primary)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        } icon: {
            Image(systemName: systemImage)
                .foregroundStyle(.indigo)
        }
        .textCase(nil)
    }
}

private struct NotificationRow: View {
    let log: NotificationLog

    var body: some View {
        HStack {
            Image(systemName: "bell.fill")
                .foregroundStyle(.indigo)
            VStack(alignment: .leading) {
                Text(log.origin)
                    .font(.subheadline)
                Text(log.alert ?? "{}")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer()
            Text(Util.formatTime(log.time))
                .font(.caption)
                .foregroundStyle(.indigo)
        }
        .padding(.horizontal)
    }
}

private struct NotificationDetailSheet: View {
    let log: NotificationLog
    @ScaledMetric private var spacing: CGFloat = 16
    @ScaledMetric private var payloadCornerRadius: CGFloat = 8

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: spacing) {
                Text(log.origin)
                    .font(.headline)
                NotificationDetailRow(title: "Time", value: Util.format(log.time))
                NotificationDetailRow(title: "App Name", value: log.appName)
                NotificationDetailRow(title: "Source", value: log.source)
                if let issueType = log.issueType {
                    NotificationDetailRow(title: "Issue Type", value: issueType)
                }
                if let issueId = log.issueId {
                    NotificationDetailRow(title: "Issue ID", value: issueId)
                }
                if let type = log.type {
                    NotificationDetailRow(title: "Type", value: type)
                }
                if let analyticsId = log.analyticsId {
                    NotificationDetailRow(title: "Analytics ID", value: analyticsId)
                }
                if let proactiveId = log.proactiveId {
                    NotificationDetailRow(title: "Proactive ID", value: proactiveId)
                }
                if let payload = log.payload {
                    Text(payload)
                        .font(.system(.caption, design: .monospaced))
                        .foregroundStyle(.secondary)
                        .background(Color(.systemGray6),
                                    in: RoundedRectangle(cornerRadius: payloadCornerRadius, style: .continuous))
                }
            }
            .padding()
        }
    }
}

private struct NotificationDetailRow: View {
    let title: String
    let value: String

    var body: some View {
        HStack {
            Text(title)
                .font(.subheadline.bold())
            Spacer()
            Text(value)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.trailing)
        }
    }
}

private struct EventRow: View {
    let event: EventMessage

    private var eventName: String {
        let parts = event.message.components(separatedBy: "Helpshift event received: ")
        guard parts.count > 1 else { return event.message }
        return parts[1].components(separatedBy: ".").first ?? event.message
    }

    private var eventData: String {
        let parts = event.message.components(separatedBy: "Event Data: ")
        return parts.count > 1 ? parts[1] : "{}"
    }

    var body: some View {
        HStack {
            Image(systemName: "calendar.badge.clock")
                .foregroundStyle(.indigo)
            VStack(alignment: .leading) {
                Text(eventName)
                    .font(.subheadline)
                Text(eventData)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer()
            Text(Util.formatTime(Date()))
                .font(.caption)
                .foregroundStyle(.indigo)
        }
        .padding(.horizontal)
    }
}

private struct EventDetailSheet: View {
    let event: EventMessage
    @ScaledMetric private var spacing: CGFloat = 16

    private var eventName: String {
        let parts = event.message.components(separatedBy: "Helpshift event received: ")
        guard parts.count > 1 else { return event.message }
        return parts[1].components(separatedBy: ".").first ?? event.message
    }

    private var eventData: String {
        let parts = event.message.components(separatedBy: "Event Data: ")
        return parts.count > 1 ? parts[1] : "{}"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: spacing) {
            Text(eventName)
                .font(.headline)
            Text(eventData)
                .font(.system(.body, design: .monospaced))
                .foregroundStyle(.secondary)
            Spacer()
        }
        .padding()
    }
}

#Preview {
    NavigationView { NotificationScreen() }
}
