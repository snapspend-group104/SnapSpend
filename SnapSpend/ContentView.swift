//
//  ContentView.swift
//  SnapSpend
//
//  Created by Rafael Eskinazi on 11/25/26.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        VStack {
            Image(systemName: "doc.text.viewfinder")
                .imageScale(.large)
                .foregroundStyle(.tint)
            Text("SnapSpend")
        }
        .padding()
    }
}

#Preview {
    ContentView()
}
