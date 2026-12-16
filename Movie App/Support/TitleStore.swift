//
//  TitleStore.swift
//  Movie App
//
//  Created by Connor on 12/15/26.
//

import SwiftData

extension ModelContext {
    // saves a title right away, undoes the insert and throws if saving fails so it doesn't show up in saved anyway
    func saveTitle(_ title: Title) throws {
        insert(title)

        do {
            try save()
        } catch {
            rollback()
            throw DataStoreError.saveFailed(underlyingError: error)
        }
    }

    // deletes a saved title right away, puts it back and throws if saving fails since it wasn't really deleted
    func removeTitle(_ title: Title) throws {
        delete(title)

        do {
            try save()      // without this the delete could be lost if the app closes before autosave
        } catch {
            rollback()
            throw DataStoreError.deleteFailed(underlyingError: error)
        }
    }
}
