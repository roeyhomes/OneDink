import SwiftUI

struct EventDetailsView: View {
    @EnvironmentObject private var tournaments: TournamentsStore
    @EnvironmentObject private var groupsStore: GroupsStore

    let event: Event

    private var isGroupPlay: Bool {
        event.tournamentTitle == "Group Play"
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                // Header icon
                Circle()
                    .fill(event.color.gradient)
                    .frame(width: 80, height: 80)
                    .overlay(Image(systemName: "trophy.fill").foregroundColor(.white))
                    .padding(.top, 8)

                // Titles
                Text(isGroupPlay ? event.location : event.tournamentTitle)
                    .font(.title2).bold()
                    .multilineTextAlignment(.center)
                if !isGroupPlay {
                    Text(event.title)
                        .font(.headline)
                        .multilineTextAlignment(.center)
                }

                // Meta rows
                VStack(spacing: 8) {
                    HStack {
                        Label(event.dateString, systemImage: "calendar")
                        Spacer()
                        Label(String(format: "%.1f mi", event.distanceMiles), systemImage: "location")
                    }
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                    HStack {
                        Label("\(event.attendees) going", systemImage: "person.3")
                        Spacer()
                        Label(String(format: "DUPR %.1f", event.dupr), systemImage: "chart.bar")
                    }
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                    HStack {
                        Text(event.surface.rawValue)
                            .font(.caption).bold()
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Capsule().fill(Color(.systemGray6)))
                        Text(event.mode.rawValue)
                            .font(.caption).bold()
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Capsule().fill(Color(.systemGray6)))
                        if event.isProTournament {
                            Label("Pro", systemImage: "star.fill")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        if event.hasPrizeMoney {
                            Label("Prize $", systemImage: "dollarsign.circle.fill")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                    }
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(Color(.secondarySystemBackground))
                )
                .padding(.horizontal)

                // Cost row
                HStack {
                    Label(event.isFree ? "Free" : "Paid", systemImage: event.isFree ? "checkmark.circle.fill" : "creditcard.fill")
                        .foregroundColor(event.isFree ? .green : .orange)
                    Spacer()
                }
                .padding(.horizontal)

                // Join / Leave actions
                actionButtons
                    .padding(.horizontal)

                Spacer(minLength: 20)
            }
        }
        .navigationTitle(isGroupPlay ? "Group Play" : "Event")
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private var actionButtons: some View {
        if isGroupPlay {
            // Groups join/leave by groupName (stored in event.location for group items)
            let groupName = event.location
            if groupsStore.isJoined(groupName: groupName) {
                Button {
                    groupsStore.leave(groupName: groupName)
                } label: {
                    Text("Leave Group")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .tint(.red)
            } else {
                Button {
                    groupsStore.join(groupName: groupName, color: .teal)
                } label: {
                    Text("Join Group")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
            }
        } else {
            if tournaments.isJoined(id: event.id) {
                Button {
                    tournaments.leave(id: event.id)
                } label: {
                    Text("Leave Tournament")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .tint(.red)
            } else {
                Button {
                    tournaments.join(event)
                } label: {
                    Text("Join Tournament")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
            }
        }
    }
}
