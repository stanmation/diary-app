//
//  TimelineListView.swift
//  Diary
//
//  Created by Stanley Darmawan on 11/4/2026.
//

import SwiftUI
import SwiftData

struct TimelineListView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.editMode) var editMode
    @Query(sort: \Timeline.createdDate, order: .reverse)
    private var timelines: [Timeline]
    
    @State private var showingNewTimelineAlert = false
    @State private var newTimelineName = ""
    @State private var selectedCategory: Category = .fitness
    
    var body: some View {
        NavigationStack {
            VStack {
                if timelines.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "photo.on.rectangle.angled")
                            .font(.system(size: 48))
                            .foregroundColor(.gray)
                        
                        Text("No Timelines Yet")
                            .font(.headline)
                        
                        Text("Create your first timeline to start organizing your photos")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color(.systemBackground))
                } else {
                    List {
                        ForEach(timelines) { timeline in
                            NavigationLink(destination: TimelineDetailView(timeline: timeline)) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(timeline.name)
                                        .font(.headline)
                                    
                                    Text("\(timeline.photos.count) photos")
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                }
                                .padding(.vertical, 8)
                            }
                        }
                        .onDelete(perform: deleteTimeline)
                    }
                }
            }
            .navigationTitle("My Timelines")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    EditButton()
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingNewTimelineAlert = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingNewTimelineAlert) {
                VStack(spacing: 20) {
                    Text("New Timeline")
                        .font(.title2.bold())
                    
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Timeline Name")
                            .font(.subheadline.bold())
                        
                        TextField("Enter name", text: $newTimelineName)
                            .textFieldStyle(.roundedBorder)
                        
                        Text("Category")
                            .font(.subheadline.bold())
                            .padding(.top, 8)
                        
                        Picker("Category", selection: $selectedCategory) {
                            ForEach(Category.allCases, id: \.self) { category in
                                Label(category.displayName, systemImage: category.icon)
                                    .tag(category)
                            }
                        }
                        .pickerStyle(.menu)
                    }
                    
                    HStack(spacing: 12) {
                        Button("Cancel") {
                            showingNewTimelineAlert = false
                            newTimelineName = ""
                            selectedCategory = .fitness
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.gray.opacity(0.2))
                        .cornerRadius(8)
                        
                        Button("Create") {
                            createNewTimeline()
                            showingNewTimelineAlert = false
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                        .disabled(newTimelineName.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                    
                    Spacer()
                }
                .padding()
            }
        }
    }
    
    private func createNewTimeline() {
        guard !newTimelineName.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        
        let timeline = Timeline(name: newTimelineName, category: selectedCategory)
        modelContext.insert(timeline)
        
        try? modelContext.save()
        
        newTimelineName = ""
        selectedCategory = .fitness
    }
    
    private func deleteTimeline(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(timelines[index])
        }
        
        try? modelContext.save()
    }
}

#Preview {
    TimelineListView()
        .modelContainer(for: Timeline.self, inMemory: true)
}
