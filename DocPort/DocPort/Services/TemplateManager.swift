import Foundation
import SwiftData

struct TemplateManager {
    static func createDefaultTemplates(context: ModelContext) {
        let fetchDescriptor = FetchDescriptor<RequestTemplate>()
        let existing = (try? context.fetch(fetchDescriptor)) ?? []
        if !existing.isEmpty { return }

        let templates: [RequestTemplate] = [
            RequestTemplate(
                name: "Annual Tax Package",
                industry: .accounting,
                items: [
                    TemplateItem(name: "W-2 Forms", itemDescription: "All W-2 forms", isRequired: true),
                    TemplateItem(name: "1099 Forms", itemDescription: "All 1099 forms", isRequired: true),
                    TemplateItem(name: "Mortgage Interest (1098)", isRequired: false),
                    TemplateItem(name: "Charitable Donations", itemDescription: "Receipts for donations", isRequired: false),
                    TemplateItem(name: "Business Expenses", itemDescription: "Receipts and invoices", isRequired: false),
                    TemplateItem(name: "Prior Year Tax Return", isRequired: true),
                ]
            ),
            RequestTemplate(
                name: "Client Intake Package",
                industry: .legal,
                items: [
                    TemplateItem(name: "Government-issued ID", itemDescription: "Driver's license or passport", isRequired: true),
                    TemplateItem(name: "Relevant Contracts", isRequired: true),
                    TemplateItem(name: "Court Documents", itemDescription: "If applicable", isRequired: false),
                    TemplateItem(name: "Correspondence", itemDescription: "Emails/letters related to case", isRequired: false),
                    TemplateItem(name: "Financial Records", isRequired: false),
                ]
            ),
            RequestTemplate(
                name: "Buyer Document Checklist",
                industry: .realEstate,
                items: [
                    TemplateItem(name: "Pre-approval Letter", isRequired: true),
                    TemplateItem(name: "Bank Statements (3 months)", isRequired: true),
                    TemplateItem(name: "Pay Stubs (3 months)", isRequired: true),
                    TemplateItem(name: "Tax Returns (2 years)", isRequired: true),
                    TemplateItem(name: "Photo ID", isRequired: true),
                ]
            ),
            RequestTemplate(
                name: "Insurance Claim Documents",
                industry: .insurance,
                items: [
                    TemplateItem(name: "Policy Document", isRequired: true),
                    TemplateItem(name: "Incident Report", isRequired: true),
                    TemplateItem(name: "Photos of Damage", isRequired: true),
                    TemplateItem(name: "Repair Estimates", isRequired: false),
                    TemplateItem(name: "Medical Records", itemDescription: "If applicable", isRequired: false),
                ]
            ),
        ]

        for template in templates {
            context.insert(template)
        }
    }
}
