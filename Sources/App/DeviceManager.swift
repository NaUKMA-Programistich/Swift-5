import Foundation

class DeviceManager {
    var devices: [String: Device] = [:]
    // deviceId - desktopId
    var accessoryData: [String: String] = [:]
    
    private func notExitDevice(by id: String) -> Bool {
        return accessoryData[id] == nil && devices[id] == nil
    }
    
    func addDevice(device: Device?, desktopId: String?) -> Bool {
        guard let deviceNotNull = device else { return false }
        guard notExitDevice(by: deviceNotNull.id) else { return false }
        
        switch deviceNotNull.type {
        case .desktop:
            guard let desktop = Desktop(
                id: deviceNotNull.id,
                customName: deviceNotNull.customName,
                type: deviceNotNull.type.rawValue
            ) else { return false }
            if desktopId != nil { return false }
            
            devices.updateValue(desktop, forKey: desktop.id)
            return true
        default:
            guard let desktopIdNotNull = desktopId else {
                devices.updateValue(deviceNotNull, forKey: deviceNotNull.id)
                return true
            }
            return addDeviceToDesktop(accessory: deviceNotNull, desktopId: desktopIdNotNull)
        }
    }
    
    private func addDeviceToDesktop(accessory: Device, desktopId: String) -> Bool {
        guard let device = devices[desktopId] else { return false }
        guard accessoryData[device.id] == nil else { return false }
        guard let desktop = device as? Desktop else { return false }
        
        guard desktop.addAccessory(accessory: accessory) else { return false }
        
        devices.updateValue(desktop, forKey: desktop.id)
        accessoryData.updateValue(desktopId, forKey: accessory.id)
        return true
    }
    
    func deleteDevice(by id: String) -> Bool {
        guard !notExitDevice(by: id) else { return false }

        if let desktopId = accessoryData[id] {
            guard let device = devices[desktopId] else { return false }
            guard let desktop = device as? Desktop else { return false }
            
            accessoryData.removeValue(forKey: id)
            return desktop.removeAccessory(by: id)
        }
        else {
            return devices.removeValue(forKey: id) != nil
        }
    }
    
    func switchLight(by id: String, lightOn: Bool) -> Bool {
        guard !notExitDevice(by: id) else { return false }

        if let desktopId = accessoryData[id] {
            guard let device = devices[desktopId] else { return false }
            guard let desktop = device as? Desktop else { return false }
            
            desktop.setupLight(for: id, lightOn: lightOn)
            devices.updateValue(desktop, forKey: desktop.id)
        }
        else {
            guard let device = devices[id] else { return false }
            device.setupLight(lightOn: lightOn)
            devices.updateValue(device, forKey: device.id)
        }
        
        return true
    }
    
    func processEffect(by id: String, effect: DeviceEffect?) -> Bool {
        guard !notExitDevice(by: id) else { return false }
        guard let effectNotNull = effect else { return false }

        if let desktopId = accessoryData[id] {
            guard let device = devices[desktopId] else { return false }
            guard let desktop = device as? Desktop else { return false }
            
            desktop.setupEffect(for: id, effect: effectNotNull)
            devices.updateValue(desktop, forKey: desktop.id)
        }
        else {
            guard let device = devices[id] else { return false }
            device.setupEffect(effect: effectNotNull)
            devices.updateValue(device, forKey: device.id)
        }
        
        return true
    }
    
    func getDossiers() -> [DeviceDossierDto] {
        return devices.values.map {
            if let desktop = $0 as? Desktop { return desktop.toDossiers()}
            else { return Array(arrayLiteral: $0.toDossier()) }
        }.reduce([], +)
    }
}
