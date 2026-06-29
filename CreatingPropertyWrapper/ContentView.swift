//
//  ContentView.swift
//  CreatingPropertyWrapper
//
//  Created by Weerawut on 29/6/2569 BE.
//

import SwiftUI

@propertyWrapper
struct Document: DynamicProperty {
    @State private var value: String = ""
    private let url: URL
    
    var wrappedValue: String {
        get { value }
        
        nonmutating set {
            do {
                try newValue.write(to: url, atomically: true, encoding: .utf8)
                value = newValue
            } catch {
                print("DEBUG: Failed to write document")
            }
        }
    }
    
    var projectedValue: Binding<String> {
        Binding(
            get: { wrappedValue },
            set: { wrappedValue = $0 }
        )
    }
    
    init(_ fileName: String) {
        let paths = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)
        self.url = paths[0].appendingPathComponent(fileName)
        let initialValue = (try? String(contentsOf: url, encoding: .utf8)) ?? ""
        _value = State(wrappedValue: initialValue)
    }
}

struct ContentView: View {
    @Document("test.txt") var document
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Editor") {
                    TextEditor(text: $document)
                        .listRowBackground(Color.black.opacity(0.1))
                }
                
                Section("Content") {
                    Text(document)
                }
                
                Button("Change Document") {
                    document = String(Int.random(in: 1...1000))
                }
                .buttonStyle(.borderedProminent)
                .frame(maxWidth: .infinity)
                .listRowBackground(Color.clear)
            }
            .navigationTitle("Simple Document")
        }
    }
}

#Preview {
    ContentView()
}
