import Foundation
import os.log

// MARK: - Log Level
/// 日志级别
enum LogLevel: Int, Comparable {
    case verbose = 0    // 详细
    case debug = 1      // 调试
    case info = 2       // 信息
    case warning = 3    // 警告
    case error = 4      // 错误
    case critical = 5   // 严重错误
    
    var emoji: String {
        switch self {
        case .verbose: return "💬"
        case .debug: return "🔍"
        case .info: return "ℹ️"
        case .warning: return "⚠️"
        case .error: return "❌"
        case .critical: return "🔥"
        }
    }
    
    var name: String {
        switch self {
        case .verbose: return "VERBOSE"
        case .debug: return "DEBUG"
        case .info: return "INFO"
        case .warning: return "WARNING"
        case .error: return "ERROR"
        case .critical: return "CRITICAL"
        }
    }
    
    var osLogType: OSLogType {
        switch self {
        case .verbose, .debug: return .debug
        case .info: return .info
        case .warning: return .default
        case .error: return .error
        case .critical: return .fault
        }
    }
    
    static func < (lhs: LogLevel, rhs: LogLevel) -> Bool {
        return lhs.rawValue < rhs.rawValue
    }
}

// MARK: - Log Category
/// 日志分类
enum LogCategory: String {
    case `default` = "Default"
    case network = "Network"
    case database = "Database"
    case ui = "UI"
    case lifecycle = "Lifecycle"
    case api = "API"
    case download = "Download"
    case business = "Business"
    case performance = "Performance"
    case security = "Security"
    
    var subsystem: String {
        return "com.englishcompanion"
    }
}

// MARK: - Logger Configuration
/// 日志配置
struct LoggerConfiguration {
    /// 最低日志级别（低于此级别的日志不会输出）
    var minimumLevel: LogLevel = .debug
    
    /// 是否启用控制台输出
    var enableConsole: Bool = true
    
    /// 是否启用文件输出
    var enableFileOutput: Bool = false
    
    /// 是否启用系统日志（os_log）
    var enableOSLog: Bool = true
    
    /// 是否显示文件名和行号
    var showFileInfo: Bool = true
    
    /// 是否显示时间戳
    var showTimestamp: Bool = true
    
    /// 是否显示线程信息
    var showThreadInfo: Bool = false
    
    /// 日志文件最大大小（字节）
    var maxLogFileSize: Int = 10 * 1024 * 1024 // 10MB
    
    /// 保留的日志文件数量
    var maxLogFiles: Int = 5
    
    /// 日期格式
    var dateFormat: String = "yyyy-MM-dd HH:mm:ss.SSS"
}

// MARK: - Logger
/// 日志管理器
class Logger {
    // MARK: - Singleton
    static let shared = Logger()
    
    // MARK: - Properties
    private var configuration: LoggerConfiguration
    private let fileManager = FileManager.default
    private let logQueue = DispatchQueue(label: "com.englishcompanion.logger", qos: .utility)
    private var currentLogFileURL: URL?
    private let dateFormatter: DateFormatter
    
    // MARK: - OSLog
    private var osLogs: [LogCategory: OSLog] = [:]
    
    // MARK: - Initialization
    private init(configuration: LoggerConfiguration = LoggerConfiguration()) {
        self.configuration = configuration
        
        // 配置日期格式化器
        self.dateFormatter = DateFormatter()
        self.dateFormatter.dateFormat = configuration.dateFormat
        self.dateFormatter.locale = Locale(identifier: "en_US_POSIX")
        
        // 初始化 OSLog
        if configuration.enableOSLog {
            for category in [LogCategory.default, .network, .database, .ui, .lifecycle, .api, .download, .business, .performance, .security] {
                osLogs[category] = OSLog(subsystem: category.subsystem, category: category.rawValue)
            }
        }
        
        // 创建日志文件
        if configuration.enableFileOutput {
            setupLogFile()
        }
    }
    
    // MARK: - Configuration
    /// 更新配置
    func updateConfiguration(_ config: LoggerConfiguration) {
        logQueue.sync {
            self.configuration = config
            self.dateFormatter.dateFormat = config.dateFormat
            
            if config.enableFileOutput && currentLogFileURL == nil {
                setupLogFile()
            }
        }
    }
    
    // MARK: - Logging Methods
    
    /// Verbose 日志
    func verbose(
        _ message: @autoclosure () -> String,
        category: LogCategory = .default,
        file: String = #file,
        function: String = #function,
        line: Int = #line
    ) {
        log(level: .verbose, message: message(), category: category, file: file, function: function, line: line)
    }
    
    /// Debug 日志
    func debug(
        _ message: @autoclosure () -> String,
        category: LogCategory = .default,
        file: String = #file,
        function: String = #function,
        line: Int = #line
    ) {
        log(level: .debug, message: message(), category: category, file: file, function: function, line: line)
    }
    
    /// Info 日志
    func info(
        _ message: @autoclosure () -> String,
        category: LogCategory = .default,
        file: String = #file,
        function: String = #function,
        line: Int = #line
    ) {
        log(level: .info, message: message(), category: category, file: file, function: function, line: line)
    }
    
    /// Warning 日志
    func warning(
        _ message: @autoclosure () -> String,
        category: LogCategory = .default,
        file: String = #file,
        function: String = #function,
        line: Int = #line
    ) {
        log(level: .warning, message: message(), category: category, file: file, function: function, line: line)
    }
    
    /// Error 日志
    func error(
        _ message: @autoclosure () -> String,
        category: LogCategory = .default,
        file: String = #file,
        function: String = #function,
        line: Int = #line
    ) {
        log(level: .error, message: message(), category: category, file: file, function: function, line: line)
    }
    
    /// Critical 日志
    func critical(
        _ message: @autoclosure () -> String,
        category: LogCategory = .default,
        file: String = #file,
        function: String = #function,
        line: Int = #line
    ) {
        log(level: .critical, message: message(), category: category, file: file, function: function, line: line)
    }
    
    // MARK: - Core Logging
    private func log(
        level: LogLevel,
        message: String,
        category: LogCategory,
        file: String,
        function: String,
        line: Int
    ) {
        // 检查日志级别
        guard level >= configuration.minimumLevel else { return }
        
        logQueue.async { [weak self] in
            guard let self = self else { return }
            
            let logMessage = self.formatLogMessage(
                level: level,
                message: message,
                category: category,
                file: file,
                function: function,
                line: line
            )
            
            // 控制台输出
            if self.configuration.enableConsole {
                print(logMessage)
            }
            
            // 文件输出
            if self.configuration.enableFileOutput {
                self.writeToFile(logMessage)
            }
            
            // 系统日志
            if self.configuration.enableOSLog, let osLog = self.osLogs[category] {
                os_log("%{public}@", log: osLog, type: level.osLogType, message)
            }
        }
    }
    
    // MARK: - Formatting
    private func formatLogMessage(
        level: LogLevel,
        message: String,
        category: LogCategory,
        file: String,
        function: String,
        line: Int
    ) -> String {
        var components: [String] = []
        
        // 时间戳
        if configuration.showTimestamp {
            components.append("[\(dateFormatter.string(from: Date()))]")
        }
        
        // 日志级别
        components.append("\(level.emoji) [\(level.name)]")
        
        // 分类
        components.append("[\(category.rawValue)]")
        
        // 线程信息
        if configuration.showThreadInfo {
            let threadName = Thread.current.isMainThread ? "Main" : Thread.current.name ?? "Unknown"
            components.append("[Thread: \(threadName)]")
        }
        
        // 文件信息
        if configuration.showFileInfo {
            let fileName = (file as NSString).lastPathComponent
            components.append("[\(fileName):\(line)]")
        }
        
        // 消息
        components.append(message)
        
        return components.joined(separator: " ")
    }
    
    // MARK: - File Management
    private func setupLogFile() {
        guard let logsDirectory = getLogsDirectory() else { return }
        
        // 创建日志目录
        if !fileManager.fileExists(atPath: logsDirectory.path) {
            try? fileManager.createDirectory(at: logsDirectory, withIntermediateDirectories: true)
        }
        
        // 清理旧日志
        cleanupOldLogs()
        
        // 创建新日志文件
        let fileName = "log_\(dateFormatter.string(from: Date()).replacingOccurrences(of: " ", with: "_").replacingOccurrences(of: ":", with: "-")).txt"
        currentLogFileURL = logsDirectory.appendingPathComponent(fileName)
    }
    
    private func writeToFile(_ message: String) {
        guard let logFileURL = currentLogFileURL else { return }
        
        let logLine = message + "\n"
        
        if let data = logLine.data(using: .utf8) {
            if fileManager.fileExists(atPath: logFileURL.path) {
                // 检查文件大小
                if let attributes = try? fileManager.attributesOfItem(atPath: logFileURL.path),
                   let fileSize = attributes[.size] as? Int,
                   fileSize > configuration.maxLogFileSize {
                    // 文件太大，创建新文件
                    setupLogFile()
                    writeToFile(message)
                    return
                }
                
                // 追加到现有文件
                if let fileHandle = try? FileHandle(forWritingTo: logFileURL) {
                    fileHandle.seekToEndOfFile()
                    fileHandle.write(data)
                    fileHandle.closeFile()
                }
            } else {
                // 创建新文件
                try? data.write(to: logFileURL)
            }
        }
    }
    
    private func getLogsDirectory() -> URL? {
        guard let documentsDirectory = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first else {
            return nil
        }
        return documentsDirectory.appendingPathComponent("Logs", isDirectory: true)
    }
    
    private func cleanupOldLogs() {
        guard let logsDirectory = getLogsDirectory(),
              let logFiles = try? fileManager.contentsOfDirectory(at: logsDirectory, includingPropertiesForKeys: [.creationDateKey], options: [.skipsHiddenFiles]) else {
            return
        }
        
        // 按创建时间排序
        let sortedFiles = logFiles.sorted { url1, url2 in
            guard let date1 = try? url1.resourceValues(forKeys: [.creationDateKey]).creationDate,
                  let date2 = try? url2.resourceValues(forKeys: [.creationDateKey]).creationDate else {
                return false
            }
            return date1 > date2
        }
        
        // 删除超出数量的旧文件
        if sortedFiles.count > configuration.maxLogFiles {
            for fileURL in sortedFiles.dropFirst(configuration.maxLogFiles) {
                try? fileManager.removeItem(at: fileURL)
            }
        }
    }
    
    // MARK: - Utility Methods
    
    /// 获取所有日志文件
    func getAllLogFiles() -> [URL] {
        guard let logsDirectory = getLogsDirectory(),
              let logFiles = try? fileManager.contentsOfDirectory(at: logsDirectory, includingPropertiesForKeys: nil, options: [.skipsHiddenFiles]) else {
            return []
        }
        return logFiles
    }
    
    /// 清除所有日志文件
    func clearAllLogs() {
        guard let logsDirectory = getLogsDirectory() else { return }
        try? fileManager.removeItem(at: logsDirectory)
        try? fileManager.createDirectory(at: logsDirectory, withIntermediateDirectories: true)
        currentLogFileURL = nil
    }
    
    /// 导出日志文件
    func exportLogs(to destinationURL: URL) throws {
        guard let logsDirectory = getLogsDirectory() else {
            throw NSError(domain: "Logger", code: -1, userInfo: [NSLocalizedDescriptionKey: "日志目录不存在"])
        }
        
        // 压缩所有日志文件
        let logFiles = getAllLogFiles()
        guard !logFiles.isEmpty else {
            throw NSError(domain: "Logger", code: -2, userInfo: [NSLocalizedDescriptionKey: "没有可导出的日志文件"])
        }
        
        // 这里可以实现压缩逻辑，简单起见直接复制第一个文件
        if let firstLog = logFiles.first {
            try fileManager.copyItem(at: firstLog, to: destinationURL)
        }
    }
}

// MARK: - Global Convenience Functions
/// 全局 Verbose 日志
func logVerbose(
    _ message: @autoclosure () -> String,
    category: LogCategory = .default,
    file: String = #file,
    function: String = #function,
    line: Int = #line
) {
    Logger.shared.verbose(message(), category: category, file: file, function: function, line: line)
}

/// 全局 Debug 日志
func logDebug(
    _ message: @autoclosure () -> String,
    category: LogCategory = .default,
    file: String = #file,
    function: String = #function,
    line: Int = #line
) {
    Logger.shared.debug(message(), category: category, file: file, function: function, line: line)
}

/// 全局 Info 日志
func logInfo(
    _ message: @autoclosure () -> String,
    category: LogCategory = .default,
    file: String = #file,
    function: String = #function,
    line: Int = #line
) {
    Logger.shared.info(message(), category: category, file: file, function: function, line: line)
}

/// 全局 Warning 日志
func logWarning(
    _ message: @autoclosure () -> String,
    category: LogCategory = .default,
    file: String = #file,
    function: String = #function,
    line: Int = #line
) {
    Logger.shared.warning(message(), category: category, file: file, function: function, line: line)
}

/// 全局 Error 日志
func logError(
    _ message: @autoclosure () -> String,
    category: LogCategory = .default,
    file: String = #file,
    function: String = #function,
    line: Int = #line
) {
    Logger.shared.error(message(), category: category, file: file, function: function, line: line)
}

/// 全局 Critical 日志
func logCritical(
    _ message: @autoclosure () -> String,
    category: LogCategory = .default,
    file: String = #file,
    function: String = #function,
    line: Int = #line
) {
    Logger.shared.critical(message(), category: category, file: file, function: function, line: line)
}

// MARK: - Network Logging Extension
extension Logger {
    /// 记录网络请求
    func logRequest(_ request: URLRequest) {
        var message = "Request: \(request.httpMethod ?? "UNKNOWN") \(request.url?.absoluteString ?? "Unknown URL")"
        
        if let headers = request.allHTTPHeaderFields, !headers.isEmpty {
            message += "\nHeaders: \(headers)"
        }
        
        if let body = request.httpBody, let bodyString = String(data: body, encoding: .utf8) {
            message += "\nBody: \(bodyString)"
        }
        
        debug(message, category: .network)
    }
    
    /// 记录网络响应
    func logResponse(_ response: HTTPURLResponse, data: Data?) {
        var message = "Response: \(response.statusCode) \(response.url?.absoluteString ?? "Unknown URL")"
        
        if let data = data, let responseString = String(data: data, encoding: .utf8) {
            message += "\nData: \(responseString)"
        }
        
        if (200...299).contains(response.statusCode) {
            debug(message, category: .network)
        } else {
            error(message, category: .network)
        }
    }
}

// MARK: - Performance Logging Extension
extension Logger {
    /// 测量代码执行时间
    func measure<T>(
        _ description: String,
        category: LogCategory = .performance,
        block: () throws -> T
    ) rethrows -> T {
        let startTime = Date()
        defer {
            let duration = Date().timeIntervalSince(startTime)
            info("\(description) 执行时间: \(String(format: "%.3f", duration))秒", category: category)
        }
        return try block()
    }
    
    /// 异步测量执行时间
    @available(iOS 13.0, *)
    func measureAsync<T>(
        _ description: String,
        category: LogCategory = .performance,
        block: () async throws -> T
    ) async rethrows -> T {
        let startTime = Date()
        defer {
            let duration = Date().timeIntervalSince(startTime)
            info("\(description) 执行时间: \(String(format: "%.3f", duration))秒", category: category)
        }
        return try await block()
    }
}
