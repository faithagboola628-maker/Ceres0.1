//
//  Ceres0_1App.swift
//  Ceres0.1
//
//  Created by Faith Agboola on 9/18/25.
//

import SwiftUI
import FirebaseCore
import FirebaseAppCheck

class AppDelegate: NSObject, UIApplicationDelegate {
  func application(_ application: UIApplication,
                   didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
      // ⚡️ Hardcode debug token here BEFORE configuring Firebase
      let debugToken = "915EEE5B-07AC-4307-A0C6-60F5E41B2548"
      // Remove any existing token to avoid Firebase picking up the old one
      UserDefaults.standard.removeObject(forKey: "FIRDebugEnabled")
      UserDefaults.standard.set(debugToken, forKey: "FIRDebugEnabled")

      // Set up debug provider for App Check
      let providerFactory = AppCheckDebugProviderFactory()
      AppCheck.setAppCheckProviderFactory(providerFactory)
      
      let config = URLSessionConfiguration.default
      config.timeoutIntervalForRequest = 120  // 2 minutes
      config.timeoutIntervalForResource = 300 // 5 minutes
      URLSession.shared.configuration.timeoutIntervalForRequest = 120
      URLSession.shared.configuration.timeoutIntervalForResource = 300



    FirebaseApp.configure()

    return true
  }
}


@main
struct Ceres0_1App: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    let persistenceController = PersistenceController.shared
    @Bindable private var recipeStore = RecipeStore()


    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environment(recipeStore)
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
