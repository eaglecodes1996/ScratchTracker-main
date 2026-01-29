//
//  DeviceIDManager.swift
//  ScratchTracker
//
//  Manages device ID for backend authentication
//

import Foundation
import UIKit

class DeviceIDManager {
    static let shared = DeviceIDManager()
    
    private let deviceIDKey = "scratchtracker_device_id"
    
    var deviceID: String {
        if let storedID = UserDefaults.standard.string(forKey: deviceIDKey) {
            return storedID
        } else {
            let newID = UIDevice.current.identifierForVendor?.uuidString ?? UUID().uuidString
            UserDefaults.standard.set(newID, forKey: deviceIDKey)
            return newID
        }
    }
    
    private init() {}
}




