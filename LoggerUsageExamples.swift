import Foundation

// MARK: - Logger 使用示例
class LoggerUsageExamples {
    
    // MARK: - 基本使用
    
    /// 示例1: 基本日志输出
    func example1_basicLogging() {
        // 使用全局函数
        logVerbose("这是详细日志")
        logDebug("这是调试日志")
        logInfo("这是信息日志")
        logWarning("这是警告日志")
        logError("这是错误日志")
        logCritical("这是严重错误日志")
        
        // 使用 Logger 实例
        Logger.shared.debug("调试信息")
        Logger.shared.info("应用启动成功")
        Logger.shared.error("发生错误")
    }
    
    /// 示例2: 分类日志
    func example2_categoryLogging() {
        // 网络日志
        logDebug("开始网络请求", category: .network)
        logInfo("请求成功，耗时 1.2s", category: .network)
        
        // 数据库日志
        logDebug("查询用户数据", category: .database)
        logError("数据库连接失败", category: .database)
        
        // UI 日志
        logInfo("用户点击按钮", category: .ui)
        
        // 生命周期日志
        logInfo("应用进入后台", category: .lifecycle)
        
        // 下载日志
        logInfo("开始下载文件", category: .download)
        logDebug("下载进度: 50%", category: .download)
        
        // 性能日志
        logWarning("页面加载时间过长", category: .performance)
        
        // 安全日志
        logError("检测到安全威胁", category: .security)
    }
    
    /// 示例3: 配置日志
    func example3_configuration() {
        // 获取当前配置
        var config = LoggerConfiguration()
        
        // Debug 模式配置
        config.minimumLevel = .debug
        config.enableConsole = true
        config.enableFileOutput = false
        config.enableOSLog = true
        config.showFileInfo = true
        config.showTimestamp = true
        config.showThreadInfo = false
        
        // Release 模式配置
        config.minimumLevel = .warning
        config.enableConsole = false
        config.enableFileOutput = true
        config.enableOSLog = true
        
        // 更新配置
        Logger.shared.updateConfiguration(config)
        
        logInfo("配置已更新")
    }
    
    /// 示例4: 文件日志管理
    func example4_fileManagement() {
        // 启用文件日志
        var config = LoggerConfiguration()
        config.enableFileOutput = true
        config.maxLogFileSize = 5 * 1024 * 1024 // 5MB
        config.maxLogFiles = 10
        Logger.shared.updateConfiguration(config)
        
        // 写入一些日志
        logInfo("这是文件日志测试")
        logError("这是错误日志")
        
        // 获取所有日志文件
        let logFiles = Logger.shared.getAllLogFiles()
        print("日志文件数量: \(logFiles.count)")
        for file in logFiles {
            print("日志文件: \(file.lastPathComponent)")
        }
        
        // 导出日志
        if let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first {
            let exportPath = documentsPath.appendingPathComponent("exported_log.txt")
            do {
                try Logger.shared.exportLogs(to: exportPath)
                print("日志已导出到: \(exportPath.path)")
            } catch {
                print("导出失败: \(error)")
            }
        }
        
        // 清除所有日志（谨慎使用）
        // Logger.shared.clearAllLogs()
    }
    
    // MARK: - 高级使用
    
    /// 示例5: 性能测量
    func example5_performanceMeasurement() {
        // 同步方法测量
        let result = Logger.shared.measure("数据处理") {
            // 模拟耗时操作
            var sum = 0
            for i in 0..<1000000 {
                sum += i
            }
            return sum
        }
        print("计算结果: \(result)")
        
        // 带分类的性能测量
        Logger.shared.measure("网络请求", category: .network) {
            // 模拟网络请求
            Thread.sleep(forTimeInterval: 0.5)
        }
    }
    
    /// 示例6: 异步性能测量
    @available(iOS 13.0, *)
    func example6_asyncPerformanceMeasurement() async {
        let result = await Logger.shared.measureAsync("异步数据加载") {
            // 模拟异步操作
            try? await Task.sleep(nanoseconds: 500_000_000)
            return "数据加载完成"
        }
        print(result)
    }
    
    /// 示例7: 网络请求日志
    func example7_networkLogging() {
        // 创建请求
        var request = URLRequest(url: URL(string: "https://api.example.com/users")!)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer token123", forHTTPHeaderField: "Authorization")
        
        let body = ["username": "test", "password": "123456"]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        
        // 记录请求
        Logger.shared.logRequest(request)
        
        // 模拟响应
        let response = HTTPURLResponse(
            url: request.url!,
            statusCode: 200,
            httpVersion: nil,
            headerFields: nil
        )!
        
        let responseData = """
        {
            "success": true,
            "data": {
                "userId": "12345",
                "token": "abc123"
            }
        }
        """.data(using: .utf8)
        
        // 记录响应
        Logger.shared.logResponse(response, data: responseData)
    }
    
    /// 示例8: 实际场景 - 用户登录
    func example8_loginScenario(username: String, password: String) {
        logInfo("用户开始登录", category: .business)
        logDebug("用户名: \(username)", category: .business)
        
        // 验证输入
        guard !username.isEmpty else {
            logWarning("用户名为空", category: .business)
            return
        }
        
        guard !password.isEmpty else {
            logWarning("密码为空", category: .business)
            return
        }
        
        // 发起网络请求
        logInfo("发起登录请求", category: .network)
        
        // 模拟网络请求
        Logger.shared.measure("登录请求", category: .performance) {
            Thread.sleep(forTimeInterval: 0.3)
        }
        
        // 处理响应
        let success = true
        if success {
            logInfo("登录成功", category: .business)
        } else {
            logError("登录失败: 用户名或密码错误", category: .business)
        }
    }
    
    /// 示例9: 实际场景 - 文件下载
    func example9_downloadScenario(fileURL: String) {
        logInfo("开始下载文件: \(fileURL)", category: .download)
        
        // 检查网络
        logDebug("检查网络连接", category: .download)
        
        // 开始下载
        Logger.shared.measure("文件下载", category: .download) {
            // 模拟下载过程
            for progress in stride(from: 0, through: 100, by: 10) {
                logDebug("下载进度: \(progress)%", category: .download)
                Thread.sleep(forTimeInterval: 0.1)
            }
        }
        
        logInfo("文件下载完成", category: .download)
    }
    
    /// 示例10: 实际场景 - 错误处理
    func example10_errorHandling() {
        do {
            logDebug("开始处理数据", category: .business)
            
            // 模拟可能出错的操作
            let data = try processData()
            
            logInfo("数据处理成功: \(data)", category: .business)
        } catch let error as NSError {
            logError("数据处理失败: \(error.localizedDescription)", category: .business)
            logDebug("错误详情: \(error)", category: .business)
            
            // 严重错误
            if error.code == -1001 {
                logCritical("严重错误: 网络超时", category: .network)
            }
        }
    }
    
    private func processData() throws -> String {
        // 模拟数据处理
        if Bool.random() {
            return "处理成功"
        } else {
            throw NSError(domain: "DataProcessing", code: -1, userInfo: [NSLocalizedDescriptionKey: "数据格式错误"])
        }
    }
    
    // MARK: - 最佳实践
    
    /// 示例11: 条件日志（避免不必要的字符串拼接）
    func example11_conditionalLogging() {
        // ❌ 不推荐：即使不打印，也会执行字符串拼接
        let expensiveData = computeExpensiveData()
        logDebug("数据: \(expensiveData)")
        
        // ✅ 推荐：使用 @autoclosure，只有在需要时才计算
        logDebug("数据: \(computeExpensiveData())")
    }
    
    private func computeExpensiveData() -> String {
        // 模拟耗时操作
        return "计算结果"
    }
    
    /// 示例12: 分级日志策略
    func example12_logLevelStrategy() {
        // 开发阶段：使用 verbose 和 debug
        logVerbose("详细调试信息", category: .default)
        logDebug("开发调试信息", category: .default)
        
        // 测试阶段：使用 info 和 warning
        logInfo("重要信息", category: .default)
        logWarning("需要注意的问题", category: .default)
        
        // 生产阶段：只使用 error 和 critical
        logError("错误信息", category: .default)
        logCritical("严重错误，需要立即处理", category: .default)
    }
}

// MARK: - 在 AppDelegate 中初始化
extension LoggerUsageExamples {
    /// 示例13: 应用启动配置
    static func setupLogger() {
        var config = LoggerConfiguration()
        
        #if DEBUG
        // Debug 模式配置
        config.minimumLevel = .verbose
        config.enableConsole = true
        config.enableFileOutput = true
        config.showFileInfo = true
        config.showTimestamp = true
        config.showThreadInfo = true
        #else
        // Release 模式配置
        config.minimumLevel = .warning
        config.enableConsole = false
        config.enableFileOutput = true
        config.showFileInfo = false
        config.showTimestamp = true
        config.showThreadInfo = false
        #endif
        
        Logger.shared.updateConfiguration(config)
        
        logInfo("Logger 初始化完成")
    }
}
