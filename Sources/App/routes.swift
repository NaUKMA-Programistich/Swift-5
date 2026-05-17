import Vapor

func routes(_ app: Application) throws {
    func parseResult(invoke: () -> Bool) -> Int {
        let result: Bool? = invoke()
        switch result {
        case true: return 200
        default: return 400
        }
    }
    
    let devicesManager: DeviceManager = DeviceManager()

    // 1
    app.post("device") { req -> Int in
        let id = try req.content.get(String.self, at: "id")
        let customName = try req.content.get(String?.self, at: "custom_name") // optional
        let type = try req.content.get(String.self, at: "type")
        let desktopId = try req.content.get(String?.self, at: "desktop_id") // optional
        
        let device = Device(id: id, customName: customName, type: type)
        
        return parseResult {
            devicesManager.addDevice(device: device, desktopId: desktopId)
        }
    }

    // 2
    app.delete("device") { req -> Int in
        let id = try req.content.get(String.self, at: "id")

        return parseResult { devicesManager.deleteDevice(by: id) }
    }

    // 3
    app.put("device", "light") { req -> Int in
        let id = try req.content.get(String.self, at: "id")
        let lightOn = try req.content.get(Bool.self, at: "on")

        return parseResult {
            devicesManager.switchLight(by: id, lightOn: lightOn)
        }
    }

    // 4
    app.put("device", "effect") { req -> Int in
        let id = try req.content.get(String.self, at: "id")
        let effectName = try req.content.get(String.self, at: "effect_name")
        let colors = try req.content.get([String].self, at: "colors")
        let speed = try req.content.get(String?.self, at: "speed")
        let direction = try req.content.get(String?.self, at: "direction")
        
        let deviceEffectType = DeviceEffectType(name: effectName, speed: speed, direction: direction)
        let deviceEffect = DeviceEffect(colors: colors, type: deviceEffectType)

        return parseResult {
            devicesManager.processEffect(by: id, effect: deviceEffect)
        }
    }

    // 5
    app.get("devices") { req -> [DeviceDossierDto] in
        return devicesManager.getDossiers()
    }
}
