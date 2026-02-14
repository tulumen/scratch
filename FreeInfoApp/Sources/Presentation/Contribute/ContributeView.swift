import SwiftUI

// MARK: - Contribute View (submit/edit content with markdown editor)

struct ContributeView: View {
    @EnvironmentObject private var communityService: CommunityService
    @EnvironmentObject private var authService: AuthService

    @State private var title = ""
    @State private var body = ""
    @State private var selectedCategory: ContentCategory = .education
    @State private var tagsText = ""
    @State private var selectedLicense: CreativeCommonsLicense = .ccBySa
    @State private var selectedLanguage: Language = .english
    @State private var isSubmitting = false
    @State private var showSuccessAlert = false
    @State private var showAuthAlert = false
    @State private var showPreview = false

    var body: some View {
        NavigationStack {
            Form {
                // Auth check
                if authService.currentUser?.isAnonymous == true || authService.currentUser == nil {
                    Section {
                        VStack(spacing: 12) {
                            Image(systemName: "person.crop.circle.badge.plus")
                                .font(.largeTitle)
                                .foregroundColor(.accentColor)
                            Text("Sign in to contribute")
                                .font(.headline)
                            Text("Create an account to submit articles, translations, and participate in discussions.")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                    }
                } else {
                    contentForm
                }
            }
            .navigationTitle("Contribute")
            .toolbar {
                ToolbarItemGroup(placement: .navigationBarTrailing) {
                    Button("Preview") { showPreview = true }
                        .disabled(title.isEmpty || body.isEmpty)

                    Button("Submit") { submitContent() }
                        .disabled(title.isEmpty || body.isEmpty || isSubmitting)
                        .fontWeight(.semibold)
                }
            }
            .sheet(isPresented: $showPreview) {
                contentPreview
            }
            .alert("Content Submitted", isPresented: $showSuccessAlert) {
                Button("OK") { resetForm() }
            } message: {
                Text("Your contribution has been submitted for review. Thank you!")
            }
        }
    }

    // MARK: - Content Form

    private var contentForm: some View {
        Group {
            Section("Article Details") {
                TextField("Title", text: $title)

                Picker("Category", selection: $selectedCategory) {
                    ForEach(ContentCategory.allCases, id: \.self) { cat in
                        Label(cat.displayName, systemImage: cat.systemImageName)
                            .tag(cat)
                    }
                }

                Picker("Language", selection: $selectedLanguage) {
                    ForEach(Language.supported) { lang in
                        Text("\(lang.nativeName) (\(lang.name))")
                            .tag(lang)
                    }
                }

                TextField("Tags (comma-separated)", text: $tagsText)
            }

            Section("Content (Markdown supported)") {
                TextEditor(text: $body)
                    .frame(minHeight: 300)
                    .font(.system(.body, design: .monospaced))
            }

            Section("License") {
                Picker("License", selection: $selectedLicense) {
                    Text(CreativeCommonsLicense.ccBySa.displayName).tag(CreativeCommonsLicense.ccBySa)
                    Text(CreativeCommonsLicense.ccBy.displayName).tag(CreativeCommonsLicense.ccBy)
                    Text(CreativeCommonsLicense.ccByNc.displayName).tag(CreativeCommonsLicense.ccByNc)
                    Text(CreativeCommonsLicense.ccByNcSa.displayName).tag(CreativeCommonsLicense.ccByNcSa)
                    Text(CreativeCommonsLicense.cc0.displayName).tag(CreativeCommonsLicense.cc0)
                    Text(CreativeCommonsLicense.publicDomain.displayName).tag(CreativeCommonsLicense.publicDomain)
                }

                Text("By submitting, you agree to license your content under the selected Creative Commons license.")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Section("Guidelines") {
                VStack(alignment: .leading, spacing: 8) {
                    guidelineRow(icon: "checkmark.circle", text: "Original content or properly attributed")
                    guidelineRow(icon: "checkmark.circle", text: "Factual, educational, and culturally respectful")
                    guidelineRow(icon: "checkmark.circle", text: "Accessible language for a broad audience")
                    guidelineRow(icon: "xmark.circle", text: "No copyrighted material without permission")
                    guidelineRow(icon: "xmark.circle", text: "No promotional or commercial content")
                }
            }
        }
    }

    // MARK: - Preview

    private var contentPreview: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Label(selectedCategory.displayName, systemImage: selectedCategory.systemImageName)
                        .font(.caption)
                        .foregroundColor(.accentColor)

                    Text(title)
                        .font(.title)
                        .fontWeight(.bold)

                    Divider()

                    Text(body)
                        .font(.body)
                        .lineSpacing(6)

                    Divider()

                    HStack {
                        LicenseBadge(license: selectedLicense)
                        Spacer()
                        Text(selectedLanguage.nativeName)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }

                    if !parsedTags.isEmpty {
                        FlowLayout(spacing: 6) {
                            ForEach(parsedTags, id: \.self) { tag in
                                Text("#\(tag)")
                                    .font(.caption)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(Color.accentColor.opacity(0.1))
                                    .cornerRadius(8)
                            }
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Preview")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") { showPreview = false }
                }
            }
        }
    }

    // MARK: - Helpers

    private var parsedTags: [String] {
        tagsText.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
    }

    private func guidelineRow(icon: String, text: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: icon)
                .foregroundColor(icon.contains("check") ? .green : .red)
                .font(.caption)
            Text(text)
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }

    private func submitContent() {
        isSubmitting = true
        Task {
            do {
                _ = try await communityService.submitContribution(
                    title: title,
                    body: body,
                    category: selectedCategory,
                    tags: parsedTags,
                    license: selectedLicense,
                    language: selectedLanguage,
                    attachments: []
                )
                showSuccessAlert = true
            } catch {}
            isSubmitting = false
        }
    }

    private func resetForm() {
        title = ""
        body = ""
        tagsText = ""
        selectedCategory = .education
        selectedLicense = .ccBySa
    }
}
