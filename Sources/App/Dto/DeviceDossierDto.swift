//
//  DeviceDossierDto.swift
//  
//
//  Created by Alex Frankiv on 16.10.2021.
//

import Foundation
import Vapor

struct DeviceDossierDto: Codable, Content {

    // general info
    let id: String
    let name: String
    let type: String
    /// For `Desktop` only
    let subdeviceIds: [String]?

    // lighting
    let lightOn: Bool
    let effect: String
    let colors: [String]
    let speed: String?
    let direction: String?
}
