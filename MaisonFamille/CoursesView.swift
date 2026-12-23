import SwiftUI

struct CoursesView: View {
    @EnvironmentObject private var store: FamilyStore
    @State private var newItem = ""
    @State private var selectedCategory: GroceryCategory = .baby
    @State private var filter: GroceryCategory?

    private var visibleItems: [GroceryItem] {
        let items = store.groceries.filter { filter == nil || $0.category == filter }
        return items.sorted { !$0.isChecked && $1.isChecked }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 19) {
                summaryCard
                addItemCard
                categoryFilters
                VStack(spacing: 10) {
                    ForEach(visibleItems) { item in
                        groceryRow(item)
                            .transition(.asymmetric(insertion: .move(edge: .top).combined(with: .opacity), removal: .move(edge: .trailing).combined(with: .opacity)))
                    }
                    if visibleItems.isEmpty {
                        SoftCard {
                            VStack(spacing: 9) {
                                Image(systemName: "basket")
                                    .font(.system(size: 28))
                                    .foregroundStyle(Color.secondaryInk.opacity(0.65))
                                Text("Rien dans cette catégorie")
                                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                                    .foregroundStyle(Color.secondaryInk)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 3)
            .padding(.bottom, 24)
        }
        .scrollIndicators(.hidden)
    }

    private var summaryCard: some View {
        HStack(spacing: 13) {
            Image(systemName: "basket.fill")
                .font(.system(size: 21, weight: .semibold))
                .foregroundStyle(Color.mint)
                .frame(width: 48, height: 48)
                .background(Color.mint.opacity(0.15), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            VStack(alignment: .leading, spacing: 4) {
                Text("La petite liste maligne")
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.ink)
                let remaining = store.groceries.filter { !$0.isChecked }.count
                Text(remaining == 0 ? "Tout est dans le panier !" : "\(remaining) article\(remaining > 1 ? "s" : "") à trouver")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(Color.secondaryInk)
            }
            Spacer()
            Text("🛒")
                .font(.system(size: 28))
        }
        .padding(16)
        .background(Color.mint.opacity(0.1), in: RoundedRectangle(cornerRadius: 21, style: .continuous))
    }

    private var addItemCard: some View {
        SoftCard {
            VStack(alignment: .leading, spacing: 13) {
                SectionLabel(title: "Ajouter un article")
                HStack(spacing: 9) {
                    TextField("Ex. couches", text: $newItem)
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .padding(.horizontal, 13)
                        .frame(height: 45)
                        .background(Color.familyBackground, in: RoundedRectangle(cornerRadius: 13, style: .continuous))
                        .submitLabel(.done)
                        .onSubmit(addItem)
                    Button(action: addItem) {
                        Image(systemName: "plus")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 45, height: 45)
                            .background(Color.coral, in: RoundedRectangle(cornerRadius: 13, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Ajouter à la liste")
                    .disabled(newItem.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .opacity(newItem.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.5 : 1)
                }
                HStack(spacing: 8) {
                    ForEach(GroceryCategory.allCases) { category in
                        Button {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.75)) {
                                selectedCategory = category
                            }
                        } label: {
                            HStack(spacing: 5) {
                                Image(systemName: category.symbol)
                                    .font(.system(size: 10, weight: .bold))
                                Text(category.rawValue)
                                    .font(.system(size: 11, weight: .bold, design: .rounded))
                            }
                            .foregroundStyle(selectedCategory == category ? category.tint : Color.secondaryInk)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 8)
                            .background(selectedCategory == category ? category.tint.opacity(0.12) : Color.familyBackground, in: Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private var categoryFilters: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 8) {
                filterChip(title: "Tout", category: nil, tint: .ink)
                ForEach(GroceryCategory.allCases) { category in
                    filterChip(title: category.rawValue, category: category, tint: category.tint)
                }
            }
        }
        .scrollIndicators(.hidden)
    }

    private func filterChip(title: String, category: GroceryCategory?, tint: Color) -> some View {
        let selected = filter == category
        return Button {
            withAnimation(.spring(response: 0.32, dampingFraction: 0.76)) {
                filter = category
            }
        } label: {
            Text(title)
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundStyle(selected ? .white : Color.secondaryInk)
                .padding(.horizontal, 15)
                .padding(.vertical, 9)
                .background(selected ? tint : .white, in: Capsule())
        }
        .buttonStyle(.plain)
    }

    private func groceryRow(_ item: GroceryItem) -> some View {
        Button {
            store.toggleGrocery(item)
            softHaptic()
        } label: {
            HStack(spacing: 12) {
                Image(systemName: item.isChecked ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 22, weight: .medium))
                    .foregroundStyle(item.isChecked ? Color.mint : Color.secondaryInk.opacity(0.4))
                    .contentTransition(.symbolEffect(.replace))
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.name)
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .strikethrough(item.isChecked, color: Color.secondaryInk)
                        .foregroundStyle(item.isChecked ? Color.secondaryInk : Color.ink)
                    HStack(spacing: 5) {
                        Image(systemName: item.category.symbol)
                            .font(.system(size: 9, weight: .bold))
                        Text(item.category.rawValue)
                            .font(.system(size: 10, weight: .semibold, design: .rounded))
                    }
                    .foregroundStyle(item.category.tint)
                }
                Spacer()
                if item.isChecked {
                    Image(systemName: "sparkle")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(Color.sunshine)
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .padding(.horizontal, 15)
            .padding(.vertical, 13)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.white, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(item.name), \(item.isChecked ? "acheté" : "à acheter")")
    }

    private func addItem() {
        let name = newItem.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return }
        store.addGrocery(name: name, category: selectedCategory)
        newItem = ""
        softHaptic()
    }
}
