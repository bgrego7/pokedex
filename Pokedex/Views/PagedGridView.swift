//
//  PagedGridView.swift
//  Pokedex
//
//  Created by Branimir Gregov on 07.11.2025..
//

import SwiftUI

struct PagedGridView<Item: Identifiable, ItemView: View>: View {
    @Binding var items: [Item]
    @State private var isLoadingPage = false
    @State private var hasMorePages = true
    @State private var nextOffset = 0
    @State private var loadError: StoreError?
    
    private let getNextPage: (_ limit: Int, _ offset: Int) async throws -> [Item]
    private let pageSize: Int
    private let threshold: Int
    private let columns: Int
    private let columnSpacing: CGFloat
    private let rowSpacing: CGFloat
    private let gridPadding: CGFloat
    @ViewBuilder private let itemView: (Item) -> ItemView
    
    init(
        items: Binding<[Item]>,
        getNextPage: @escaping (_ limit: Int, _ offset: Int) async throws -> [Item],
        pageSize: Int = 24,
        threshold: Int = 6,
        columns: Int = 2,
        columnSpacing: CGFloat = 8,
        rowSpacing: CGFloat = 8,
        gridPadding: CGFloat = 8,
        @ViewBuilder itemView: @escaping (Item) -> ItemView
    ) {
        _items = items
        self.getNextPage = getNextPage
        self.pageSize = pageSize
        self.threshold = threshold
        self.columns = columns
        self.columnSpacing = columnSpacing
        self.rowSpacing = rowSpacing
        self.gridPadding = gridPadding
        self.itemView = itemView
    }
    
    var body: some View {
        VStack(spacing: 16) {
            itemsGrid()
            
            if isLoadingPage {
                ProgressView()
                    .padding(16)
            }
        }
        .task { await loadInitialPageIfNeeded() }
        .alert(
            "Something went wrong",
            isPresented: .init(
                get: { loadError != nil },
                set: { isPresented in
                    if !isPresented {
                        loadError = nil
                    }
                }
            ),
            presenting: loadError
        ) { _ in
            Button("Retry") {
                loadError = nil
                Task {
                    await loadNextPage()
                }
            }
            Button("Cancel", role: .cancel) {
                loadError = nil
            }
        } message: { error in
            Text(error.errorDescription ?? "Please try again later.")
        }
    }
}

// MARK: - View builders -
private extension PagedGridView {
    @ViewBuilder func itemsGrid() -> some View {
        ScrollView {
            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), spacing: columnSpacing), count: columns),
                spacing: rowSpacing
            ) {
                ForEach(items) { item in
                    itemView(item)
                        .onAppear {
                            Task {
                                await loadMoreIfNeeded(for: item)
                            }
                        }
                }
            }
            .padding(gridPadding)
        }
    }
}

// MARK: - Helpers -
private extension PagedGridView {
    @MainActor
    func loadInitialPageIfNeeded() async {
        guard items.isEmpty else { return }
        nextOffset = 0
        hasMorePages = true
        await loadNextPage()
    }
    
    @MainActor
    func loadMoreIfNeeded(for entry: Item) async {
        guard hasMorePages, !isLoadingPage else { return }
        guard let index = items.firstIndex(where: { $0.id == entry.id }) else { return }
        
        let thresholdIndex = max(items.count - threshold, 0)
        guard index >= thresholdIndex else { return }
        
        await loadNextPage()
    }
    
    @MainActor
    func loadNextPage() async {
        guard !isLoadingPage else { return }
        
        isLoadingPage = true
        defer { isLoadingPage = false }
        
        do {
            let page = try await getNextPage(pageSize, nextOffset)
            
            if page.isEmpty {
                hasMorePages = false
            } else {
                let existingIDs = Set(items.map(\.id))
                let newEntries = page.filter { !existingIDs.contains($0.id) }
                items.append(contentsOf: newEntries)
                nextOffset += page.count
                hasMorePages = page.count == pageSize
            }
        } catch let error as StoreError {
            loadError = error
        } catch {
            loadError = .unknown(error)
        }
    }
}
