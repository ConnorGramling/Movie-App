//
//  Styles.swift
//  Movie App
//
//  Created by Connor on 12/9/26.
//

import SwiftUI

extension Text {
    // outlined rounded button used for View and Save
    func ghostButton() -> some View {
        self
            .frame(width: 100, height: 50)
            .foregroundStyle(.buttonText)
            .bold()
            .background {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(.buttonBorder, lineWidth: 5)
            }
    }
}

extension Text {
    // small popup style for success messages, same shape as errorMessage
    func toastMessage() -> some View {
        self
            .bold()
            .padding()
            .background(.ultraThinMaterial)
            .clipShape(.rect(cornerRadius: 10))
    }
}

extension Text {
    // red text on a frosted card, used for every error shown to the user
    func errorMessage() -> some View {
        self
            .foregroundStyle(.red)
            .padding()
            .background(.ultraThinMaterial)
            .clipShape(.rect(cornerRadius: 10))
    }
}

extension Text {
    // bold message for an empty list, like no saved titles or no search results
    func emptyMessage() -> some View {
        self
            .padding()
            .font(.title3)
            .bold()
    }
}
