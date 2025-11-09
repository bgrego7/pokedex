//
//  ItemDetailsScreen.swift
//  Pokedex
//
//  Created by Branimir Gregov on 11.11.2025..
//

import SwiftUI
import SwiftData

struct ItemDetailsScreen: View {
    let itemId: Int
    
    @State private var item: ItemDetails?
    @State private var loadError: StoreError?
    
    @Environment(ItemStore.self) private var itemStore: ItemStore
    
    var body: some View {
        content()
            .navigationTitle(item?.displayName ?? "Item")
            .navigationBarTitleDisplayMode(.inline)
            .background(screenBackground())
            .toolbar {
                ToolbarItem(id: "item-number", placement: .topBarTrailing) {
                    if let item {
                        Text("#\(item.id)")
                            .font(.callout.weight(.semibold))
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 8)
                    }
                }
            }
            .task {
                await loadIfNeeded()
            }
            .alert(
                "Something went wrong",
                isPresented: .init(
                    get: { loadError != nil },
                    set: { presented in
                        if !presented {
                            loadError = nil
                        }
                    }
                ),
                presenting: loadError
            ) { _ in
                Button("Close", role: .cancel) {
                    loadError = nil
                }
                Button("Retry") {
                    Task {
                        await loadIfNeeded(force: true)
                    }
                }
            } message: { error in
                Text(errorMessage(for: error))
            }
    }
}

// MARK: - View builders -
private extension ItemDetailsScreen {
    @ViewBuilder func screenBackground() -> some View {
        LinearGradient(
            colors: [
                dominantColor,
                dominantColor.opacity(0.7),
                Color(.systemBackground)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()
    }
    
    var dominantColor: Color {
        item?.category?.badgeColor ?? Color.accentColor
    }
    
    @ViewBuilder func content() -> some View {
        if let item {
            detailsView(item: item)
        } else if let error = loadError {
            errorState(error: error)
        } else {
            ProgressView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
    
    @ViewBuilder
    func detailsView(item: ItemDetails) -> some View {
        ScrollView {
            VStack(spacing: 20) {
                header(item: item)
                
                Text(item.effectDescription)
                    .font(.caption)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(8)
            .frame(maxWidth: .infinity)
            .background(
                GeometryReader { proxy in
                    ZStack(alignment: .topTrailing) {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(.systemBackground))
                            .frame(width: proxy.size.width, height: proxy.size.height - 115)
                            .offset(y: 115)
                        
                        Image(.pokeball)
                            .renderingMode(.template)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 130, height: 130)
                            .foregroundStyle(.white.opacity(0.15))
                            .offset(x: 55, y: -55)
                    }
                }
            )
            .padding(8)
        }
    }
    
    @ViewBuilder
    func header(item: ItemDetails) -> some View {
        VStack(spacing: 18) {
            AsyncImage(url: item.imageUrl) { phase in
                switch phase {
                case .empty:
                    ProgressView()
                        .progressViewStyle(.circular)
                        .tint(.white)
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFit()
                case .failure:
                    Image(systemName: "questionmark.square.fill")
                        .resizable()
                        .scaledToFit()
                        .foregroundStyle(.white.opacity(0.7))
                @unknown default:
                    EmptyView()
                }
            }
            .frame(width: 64, height: 64)
            .padding()
            .background(
                Circle()
                    .fill(Color.white.opacity(0.15))
            )
            
            if let category = item.category {
                categoryChip(category: category)
            }
            
            Text(item.shortEffect ?? "No quick description available yet.")
                .font(.body)
                .multilineTextAlignment(.center)
        }
    }
    
    @ViewBuilder
    func categoryChip(category: ItemSummary.Category) -> some View {
        Text(category.name)
            .font(.caption.weight(.semibold))
            .foregroundStyle(dominantColor)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(
                Capsule()
                    .fill(dominantColor.opacity(0.15))
            )
    }
    
    @ViewBuilder
    func errorState(error: StoreError) -> some View {
        ContentUnavailableView(
            label: {
                Label("Unable to load item", systemImage: "exclamationmark.triangle")
            },
            description: {
                Text(errorMessage(for: error))
            },
            actions: {
                Button("Retry") {
                    Task {
                        await loadIfNeeded(force: true)
                    }
                }
            }
        )
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Helpers -
private extension ItemDetailsScreen {
    @MainActor
    func loadIfNeeded(force: Bool = false) async {
        guard force || (item == nil && loadError == nil) else { return }
        
        do {
            let details = try await itemStore.getItemDetails(id: itemId)
            item = details
            loadError = nil
        } catch let error as StoreError {
            loadError = error
        } catch {
            loadError = .unknown(error)
        }
    }
    
    func errorMessage(for error: StoreError) -> String {
        if case .notFound = error {
            return "That item doesn’t seem to exist."
        }
        return error.errorDescription ?? "Please try again later."
    }
}

#Preview {
    @Previewable @State var dependencies = StorePreviewDependencies()
    
    return PokeDexOverlay {
        NavigationStack {
            ItemDetailsScreen(itemId: 1)
        }
        .environment(dependencies.itemStore)
    }
    .modelContainer(dependencies.container)
}
