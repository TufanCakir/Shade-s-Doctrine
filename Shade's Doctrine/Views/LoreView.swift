//
//  LoreView.swift
//  Shade's Doctrine
//
//  Created by Tufan Cakir on 30.12.26.
//

import SwiftUI

struct LoreEntry: Identifiable {
    let id = UUID()
    let number: String
    let title: String
    let subtitle: String
    let description: LocalizedStringResource
}

struct LoreView: View {
    let theme: DoctrineTheme
    @Environment(\.dismiss) private var dismiss
    @State private var selectedTab: LoreTab = .chronik

    enum LoreTab: String, CaseIterable {
        case chronik = "CHRONIK"
        case saeulen = "DIE SÄULEN"
        case charaktere = "AKTEN"
    }

    private let pillars: [LoreEntry] = [
        LoreEntry(
            number: "I",
            title: "KEIN GESICHT",
            subtitle: "Handlungen zählen, niemals Ruhm",
            description:
                "Ein Shade trägt kein Wappen und hinterlässt keinen Namen. Wer gesehen werden will, gehört dem Licht – nicht dem Gleichgewicht."
        ),
        LoreEntry(
            number: "II",
            title: "KEIN ÜBERMASS",
            subtitle: "Nur so viel Gewalt wie nötig",
            description:
                "Prüfe vor jedem Schlag, ob du dein Ziel auch ohne ihn erreichst. Sobald die Gefahr vorüber ist, senke die Klinge."
        ),
        LoreEntry(
            number: "III",
            title: "KEIN ZEUGE AUS ZUFALL",
            subtitle: "Schütze die Unbeteiligten",
            description:
                "Beobachte die Wege der Menschen vor deinem Zugriff. Kreuzt ein Unbeteiligter deinen Weg, warte. Niemand darf durch deine Ungeduld zum Zeugen werden."
        ),
    ]

    private let dossiers: [LoreEntry] = [
        LoreEntry(
            number: "01",
            title: "KAELEN",
            subtitle: "Der Eingeweihte",
            description: """
                Kaelen ist ein junger Operateur der Shades. Seine Kapuze verbirgt das Gesicht. Nur an den schmalen Metallkanten seines dunklen Kragens kann sich ein Lichtstrahl fangen.

                Auf kurze Distanz wechselt er blitzschnell die Richtung. Sobald die Deckung seines Gegners eine Lücke zeigt, setzt er zum Konter an.

                Dann findet Kaelen Beweise dafür, dass ein Befehl des Ordens dazu diente, die privaten Interessen eines Einzelnen zu verschleiern. Wem schuldet er jetzt Gehorsam?
                """
        ),
        LoreEntry(
            number: "02",
            title: "VESPER",
            subtitle: "Der Architekt der Stille",
            description: """
                Kaelens Mentor trägt abgewetzte Kleidung. Eine feine Narbe zeichnet sein Gesicht. Selbst im Kampf wirkt der Veteran beinahe reglos.

                Vesper wartet, bis sein Gegner sich auf einen Angriff festlegt. Dann genügt ihm ein einziger Griff, um die Führung zu übernehmen.

                Er verlangt von Kaelen Opfer, die sein Schüler längst für vermeidbar hält. Vesper kennt den Preis seiner Befehle. Für ihn wiegt das Chaos, das er bei einem Bruch der Doctrine fürchtet, schwerer als jeder Verrat.
                """
        ),
        LoreEntry(
            number: "03",
            title: "ARCHON MALAKOR",
            subtitle: "Die Stimme des Lichts",
            description: """
                Archon Malakor plant die Feldzüge des Goldenen Zirkels. Seine breiten, spiegelnden Rüstungsplatten fangen das Licht ein. Jeder im Raum soll wissen, wo er steht.

                Er lässt offene Plätze ausleuchten und Fluchtwege mit gepanzerten Wachen besetzen. Ein Alarm genügt, um Kaelen ins Freie zu treiben. Dort kann Malakor seine Reichweite ausspielen.

                Für Malakor ist die Anonymität der Shades Feigheit. Er will ihre Taten vor aller Augen offenlegen, bis niemand mehr an einen unsichtbaren Retter glaubt.
                """
        ),
    ]

    var body: some View {
        ZStack {
            theme.background.ignoresSafeArea()

            VStack(spacing: 0) {
                // MARK: - Header
                HStack {
                    Button {
                        dismiss()
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 14, weight: .semibold))
                            Text("ZURÜCK")
                                .font(.system(size: 12, weight: .bold))
                                .tracking(3)
                        }
                        .foregroundColor(theme.primaryText.opacity(0.8))
                    }
                    .buttonStyle(.plain)

                    Spacer()

                    Text("KODEX & LORE")
                        .font(.system(size: 13, weight: .bold))
                        .tracking(4)
                        .foregroundColor(theme.primaryText)

                    Spacer()

                    // Platzhalter für symmetrische Zentrierung
                    Text("ZURÜCK")
                        .font(.system(size: 12, weight: .bold))
                        .tracking(3)
                        .opacity(0)
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 18)
                .overlay(
                    Rectangle()
                        .fill(theme.border)
                        .frame(height: 1),
                    alignment: .bottom
                )

                // MARK: - Tab-Leiste
                HStack(spacing: 0) {
                    ForEach(LoreTab.allCases, id: \.self) { tab in
                        let isSelected = selectedTab == tab
                        Button {
                            withAnimation(.easeOut(duration: 0.2)) {
                                selectedTab = tab
                            }
                        } label: {
                            VStack(spacing: 10) {
                                Text(tab.rawValue)
                                    .font(
                                        .system(
                                            size: 11,
                                            weight: isSelected
                                                ? .bold : .regular
                                        )
                                    )
                                    .tracking(3)
                                    .foregroundColor(
                                        isSelected
                                            ? theme.primaryText
                                            : theme.primaryText.opacity(0.5)
                                    )
                                Rectangle()
                                    .fill(isSelected ? theme.accent : .clear)
                                    .frame(height: 2)
                            }
                        }
                        .buttonStyle(.plain)
                        .frame(maxWidth: .infinity)
                    }
                }
                .padding(.top, 16)
                .background(theme.background)

                // MARK: - Inhalt
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 24) {
                        switch selectedTab {
                        case .chronik:
                            chronicleSection
                        case .saeulen:
                            entriesSection(items: pillars)
                        case .charaktere:
                            entriesSection(items: dossiers)
                        }
                    }
                    .padding(24)
                    .frame(maxWidth: 600, alignment: .leading)
                }
            }
        }
        .navigationBarBackButtonHidden(true)
    }

    // MARK: - Chronik-Inhalt
    private var chronicleSection: some View {
        VStack(alignment: .leading, spacing: 22) {
            // Motto-Box
            VStack(alignment: .leading, spacing: 8) {
                Text("„IM LICHT HERRSCHEN SIE.\nIM SCHATTEN ENTSCHEIDEN WIR.“")
                    .font(.system(size: 18, weight: .bold))
                    .tracking(2)
                    .foregroundColor(theme.primaryText)
                    .lineSpacing(6)

                Text("— Schwur der Shades")
                    .font(.system(size: 11, weight: .medium))
                    .tracking(2)
                    .foregroundColor(theme.accent)
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(theme.surface)
            .overlay(
                Rectangle()
                    .fill(theme.accent)
                    .frame(width: 3),
                alignment: .leading
            )

            // Kapitel
            VStack(alignment: .leading, spacing: 12) {
                Text("DER BRUCH DES LICHTS")
                    .font(.system(size: 13, weight: .bold))
                    .tracking(4)
                    .foregroundColor(theme.accent)

                Text(
                    """
                    Vor Jahrhunderten herrschte der Goldene Zirkel – ein Orden, der die Welt durch Kontrolle, Gesetze und offene Macht lenkte. Aus seinen verstoßenen Schülern, vergessenen Kriegern und Kundschaftern entstand ein Gegenbund: die Shades.

                    Sie tragen keine Wappen und beanspruchen keine Throne. Stattdessen folgen sie einer strengen, mündlich überlieferten Lehre – der Doctrine. Ihre Überzeugung ist simpel: Jede öffentliche Macht wird früher oder später korrupt.

                    Deshalb greifen die Shades nur dort ein, wo das Gleichgewicht kippt, und verschwinden, bevor ihre Namen in Geschichtsbüchern landen.

                    Doch wer kontrolliert die Shades selbst? Kaelen beginnt, den Schwur mit anderen Ohren zu hören.

                    „Wir dienen dem Gleichgewicht. Doch wer wiegt unsere Taten?“
                    """
                )
                .font(.system(size: 15, weight: .regular))
                .lineSpacing(7)
                .foregroundColor(theme.primaryText.opacity(0.85))
            }
        }
    }

    // MARK: - Wiederverwendbare Karten für Säulen & Akten
    private func entriesSection(items: [LoreEntry]) -> some View {
        VStack(spacing: 16) {
            ForEach(items) { item in
                VStack(alignment: .leading, spacing: 8) {
                    HStack(alignment: .firstTextBaseline, spacing: 10) {
                        Text(item.number)
                            .font(.system(size: 13, weight: .black))
                            .tracking(2)
                            .foregroundColor(theme.accent)

                        Text(item.title)
                            .font(.system(size: 16, weight: .bold))
                            .tracking(3)
                            .foregroundColor(theme.primaryText)
                    }

                    Text(item.subtitle.uppercased())
                        .font(.system(size: 10, weight: .semibold))
                        .tracking(2)
                        .foregroundColor(theme.primaryText.opacity(0.55))

                    Text(item.description)
                        .font(.system(size: 14, weight: .regular))
                        .lineSpacing(5)
                        .foregroundColor(theme.primaryText.opacity(0.85))
                        .padding(.top, 4)
                }
                .padding(20)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(theme.surface)
                .overlay(
                    Rectangle()
                        .stroke(theme.border, lineWidth: 1)
                )
            }
        }
    }
}

#Preview {
    LoreView(theme: .classicEdgy)
}
