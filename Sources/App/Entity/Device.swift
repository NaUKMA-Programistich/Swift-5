import Foundation

class Device {
    let id: String
    let customName: String
    let type: DeviceType
    var effect: DeviceEffect = DeviceEffect(colors: ["#FFFFFF"], type: .static)
    var lightOn: Bool = true
    
    init?(id: String, customName: String?, type: String) {
        guard let typeEnum = DeviceType(rawValue: type) else {
            return nil
        }

        self.id = id
        self.type = typeEnum
        if let customNameNotNull = customName {
            self.customName = customNameNotNull
        }
        else {
            self.customName = "\(id) \(type)"
        }
    }
    
    func setupEffect(effect: DeviceEffect) {
        self.effect = effect
    }
    
    func setupLight(lightOn: Bool) {
        self.lightOn = lightOn
    }
    
    func toDossier() -> DeviceDossierDto {
        let effect = self.effect
        return DeviceDossierDto(
                id: self.id,
                name: self.customName,
                type: self.type.rawValue,
                subdeviceIds: nil,
                lightOn: self.lightOn,
                effect: effect.type.getName(),
                colors: effect.colors,
                speed: effect.type.getSpeed(),
                direction: effect.type.getDirection()
            )
    }
}

class Desktop: Device {
    var accessories: [String: Device] = [:]
    
    func addAccessory(accessory: Device) -> Bool {
        guard accessories[accessory.id] == nil else { return false }
        accessories.updateValue(accessory, forKey: accessory.id)
        return true
    }
    
    func removeAccessory(by id: String) -> Bool {
        return accessories.removeValue(forKey: id) != nil
    }
    
    func toDossiers() -> [DeviceDossierDto] {
        var elements: [DeviceDossierDto] = accessories.values.map { $0.toDossier() }
        elements.append(self.toDesktopDossier())
        return elements
    }
    
    func toDesktopDossier() -> DeviceDossierDto {
        return DeviceDossierDto(
                id: self.id,
                name: self.customName,
                type: self.type.rawValue,
                subdeviceIds: Array(self.accessories.keys),
                lightOn: self.lightOn,
                effect: effect.type.getName(),
                colors: effect.colors,
                speed: effect.type.getSpeed(),
                direction: effect.type.getDirection()
            )
    }
    
    override func setupEffect(effect: DeviceEffect) {
        super.setupEffect(effect: effect)
        accessories.values.forEach { $0.effect = effect }
    }
    
    func setupEffect(for id: String?, effect: DeviceEffect) {
        guard let idNotNull = id else {
            self.setupEffect(effect: effect)
            return
        }
        guard let accessory = accessories[idNotNull] else { return }
        accessory.effect = effect
        accessories.updateValue(accessory, forKey: idNotNull)
    }
    
    override func setupLight(lightOn: Bool) {
        super.setupLight(lightOn: lightOn)
        accessories.values.forEach { $0.lightOn = lightOn }
    }
    
    func setupLight(for id: String?, lightOn: Bool) {
        guard let idNotNull = id else {
            self.setupLight(lightOn: lightOn)
            return
        }
        guard let accessory = accessories[idNotNull] else { return }
        accessory.lightOn = lightOn
        accessories.updateValue(accessory, forKey: idNotNull)
    }
}

enum DeviceEffectType {
    case `static`
    case blinking(SpeedEffect)
    case waving(SpeedEffect, DirectionEffect)
    
    init?(name: String?, speed: String?, direction: String?) {
        switch name {
        case "static": self = .static
        case "blinking":
            let speedEffect = SpeedEffect(rawValue: speed)
            guard let speedEffectNotNull = speedEffect else {
                return nil
            }
            self = .blinking(speedEffectNotNull)
        case "waving":
            let speedEffect = SpeedEffect(rawValue: speed)
            let directionEffect = DirectionEffect(rawValue: direction)
            
            guard let speedEffectNotNull = speedEffect, let directionEffectNotNull = directionEffect else {
                return nil
            }

            self = .waving(speedEffectNotNull, directionEffectNotNull)
        default: return nil
        }
    }
    
    func getName() -> String {
        switch self {
        case .static: return "static"
        case .blinking: return "blinking"
        case .waving: return "waving"
        }
    }
    
    func getSpeed() -> String? {
        switch self {
        case .static: return nil
        case .blinking(let speed): return speed.rawValue
        case .waving(let speed, _): return speed.rawValue
        }
    }
    
    func getDirection() -> String? {
        switch self {
        case .static: return nil
        case .blinking: return nil
        case .waving(_, let direction): return direction.rawValue
        }
    }
}

enum DeviceType: String {
    case lamp, mouse, cooler, phones, desktop
}

struct DeviceEffect {
    let colors: [String]
    let type: DeviceEffectType
    
    init(colors: [String], type: DeviceEffectType) {
        self.colors = colors
        self.type = type
    }
    
    init?(colors: [String], type: DeviceEffectType?) {
        guard let typeNotNull = type else {
            return nil
        }
        self.init(colors: colors, type: typeNotNull)
    }
}

struct ColorsEffect {
    let colors: [String]
}

enum SpeedEffect: String {
    case slow, medium, fast
    
    init?(rawValue: String?) {
        switch rawValue {
        case "slow": self = .slow
        case "medium": self = .medium
        case "fast": self = .fast
        default: return nil
        }
    }
}

enum DirectionEffect: String {
    case up, right, down, left
    
    init?(rawValue: String?) {
        switch rawValue {
        case "up": self = .up
        case "right": self = .right
        case "down": self = .down
        case "left": self = .left
        default: return nil
        }
    }
}
