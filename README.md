# Logger 使用指南

## 📚 概述

Logger 是一个功能强大的日志管理工具，支持多级别、多分类、多输出方式的日志记录。

## 🎯 核心特性

- ✅ **六个日志级别**：Verbose、Debug、Info、Warning、Error、Critical
- ✅ **十个日志分类**：Default、Network、Database、UI、Lifecycle、API、Download、Business、Performance、Security
- ✅ **三种输出方式**：控制台、文件、系统日志（OSLog）
- ✅ **丰富的配置**：支持自定义日志格式、文件管理、级别过滤
- ✅ **性能测量**：内置同步/异步代码执行时间测量
- ✅ **线程安全**：使用专用队列处理所有日志操作
- ✅ **自动轮转**：日志文件大小超限自动创建新文件

## 🚀 快速开始

### 1. 在 AppDelegate 中初始化

```swift
func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
    // 配置日志
    var config = LoggerConfiguration()
    
    #if DEBUG
    config.minimumLevel = .verbose
    config.enableConsole = true
    config.enableFileOutput = true
    config.showFileInfo = true
    config.showTimestamp = true
    #else
    config.minimumLevel = .warning
    config.enableConsole = false
    config.enableFileOutput = true
    config.showFileInfo = false
    #endif
    
    Logger.shared.updateConfiguration(config)
    logInfo("应用启动", category: .lifecycle)
    
    return true
}
```

### 2. 基本使用

```swift
// 使用全局函数（推荐）
logVerbose("详细调试信息")
logDebug("调试信息")
logInfo("普通信息")
logWarning("警告信息")
logError("错误信息")
logCritical("严重错误")

// 使用 Logger 实例
Logger.shared.debug("调试信息")
Logger.shared.info("信息")
Logger.shared.error("错误")
```

## 📋 日志级别

| 级别 | Emoji | 用途 | 示例 |
|-----|-------|------|------|
| Verbose | 💬 | 最详细的调试信息 | `logVerbose("变量 x 的值: \(x)")` |
| Debug | 🔍 | 开发调试信息 | `logDebug("进入方法 viewDidLoad")` |
| Info | ℹ️ | 重要信息 | `logInfo("用户登录成功")` |
| Warning | ⚠️ | 警告信息 | `logWarning("网络连接不稳定")` |
| Error | ❌ | 错误信息 | `logError("数据解析失败")` |
| Critical | 🔥 | 严重错误 | `logCritical("数据库损坏")` |

## 🏷️ 日志分类

### 使用分类

```swift
// 网络日志
logDebug("开始网络请求", category: .network)
logInfo("请求成功", category: .network)

// 数据库日志
logDebug("查询用户数据", category: .database)
logError("数据库连接失败", category: .database)

// UI 日志
logInfo("用户点击按钮", category: .ui)
logDebug("页面加载完成", category: .ui)

// 下载日志
logInfo("开始下载文件", category: .download)
logDebug("下载进度: 50%", category: .download)

// 业务日志
logInfo("订单创建成功", category: .business)
logError("支付失败", category: .business)

// 性能日志
logWarning("页面加载时间过长", category: .performance)

// 安全日志
logError("检测到异常登录", category: .security)
```

### 所有分类

- `default` - 默认分类
- `network` - 网络请求
- `database` - 数据库操作
- `ui` - UI 交互
- `lifecycle` - 应用生命周期
- `api` - API 调用
- `download` - 下载操作
- `business` - 业务逻辑
- `performance` - 性能监控
- `security` - 安全相关

## ⚙️ 配置选项

### LoggerConfiguration 属性

```swift
var config = LoggerConfiguration()

// 日志级别过滤
config.minimumLevel = .debug              // 最低日志级别

// 输出方式
config.enableConsole = true               // 控制台输出
config.enableFileOutput = true            // 文件输出
config.enableOSLog = true                 // 系统日志

// 显示选项
config.showFileInfo = true                // 显示文件名和行号
config.showTimestamp = true               // 显示时间戳
config.showThreadInfo = true              // 显示线程信息

// 文件管理
config.maxLogFileSize = 10 * 1024 * 1024  // 日志文件大小（10MB）
config.maxLogFiles = 5                    // 保留日志文件数量

// 日期格式
config.dateFormat = "yyyy-MM-dd HH:mm:ss.SSS"

// 应用配置
Logger.shared.updateConfiguration(config)
```

### 推荐配置

**Debug 模式：**
```swift
var config = LoggerConfiguration()
config.minimumLevel = .verbose
config.enableConsole = true
config.enableFileOutput = true
config.showFileInfo = true
config.showTimestamp = true
config.showThreadInfo = true
Logger.shared.updateConfiguration(config)
```

**Release 模式：**
```swift
var config = LoggerConfiguration()
config.minimumLevel = .warning
config.enableConsole = false
config.enableFileOutput = true
config.showFileInfo = false
config.showTimestamp = true
config.showThreadInfo = false
Logger.shared.updateConfiguration(config)
```

## 📁 文件管理

### 获取日志文件

```swift
// 获取所有日志文件
let logFiles = Logger.shared.getAllLogFiles()
print("日志文件数量: \(logFiles.count)")

for file in logFiles {
    print("文件: \(file.lastPathComponent)")
}
```

### 导出日志

```swift
if let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first {
    let exportPath = documentsPath.appendingPathComponent("exported_log.txt")
    
    do {
        try Logger.shared.exportLogs(to: exportPath)
        print("日志已导出到: \(exportPath.path)")
    } catch {
        print("导出失败: \(error)")
    }
}
```

### 清除日志

```swift
// 清除所有日志文件（谨慎使用）
Logger.shared.clearAllLogs()
```

## ⚡ 性能测量

### 同步方法测量

```swift
let result = Logger.shared.measure("数据处理") {
    // 你的代码
    var sum = 0
    for i in 0..<1000000 {
        sum += i
    }
    return sum
}
print("计算结果: \(result)")

// 输出示例：
// ℹ️ [INFO] [Performance] 数据处理 执行时间: 0.023秒
```

### 异步方法测量（iOS 13+）

```swift
let result = await Logger.shared.measureAsync("异步数据加载") {
    try? await Task.sleep(nanoseconds: 500_000_000)
    return "数据加载完成"
}
print(result)

// 输出示例：
// ℹ️ [INFO] [Performance] 异步数据加载 执行时间: 0.500秒
```

### 带分类的性能测量

```swift
Logger.shared.measure("网络请求", category: .network) {
    // 网络请求代码
}

Logger.shared.measure("数据库查询", category: .database) {
    // 数据库操作
}
```

## 🌐 网络日志

### 自动记录请求和响应

```swift
// 记录网络请求
var request = URLRequest(url: URL(string: "https://api.example.com/users")!)
request.httpMethod = "POST"
request.setValue("application/json", forHTTPHeaderField: "Content-Type")
Logger.shared.logRequest(request)

// 记录网络响应
let response = HTTPURLResponse(...)
let data = responseData
Logger.shared.logResponse(response, data: data)
```

### 输出格式

```
🔍 [DEBUG] [Network] Request: POST https://api.example.com/users
Headers: ["Content-Type": "application/json"]
Body: {"username": "test"}

🔍 [DEBUG] [Network] Response: 200 https://api.example.com/users
Data: {"success": true, "userId": "12345"}
```

## 💡 实际应用示例

### 示例 1: 用户登录

```swift
func login(username: String, password: String) {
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
    
    // 测量请求时间
    Logger.shared.measure("登录请求", category: .performance) {
        // 执行网络请求
        performLoginRequest()
    }
    
    // 处理结果
    if loginSuccess {
        logInfo("登录成功", category: .business)
    } else {
        logError("登录失败: 用户名或密码错误", category: .business)
    }
}
```

### 示例 2: 文件下载

```swift
func downloadFile(url: String) {
    logInfo("开始下载文件: \(url)", category: .download)
    
    Logger.shared.measure("文件下载", category: .download) {
        // 下载过程
        for progress in stride(from: 0, through: 100, by: 10) {
            logDebug("下载进度: \(progress)%", category: .download)
            Thread.sleep(forTimeInterval: 0.1)
        }
    }
    
    logInfo("文件下载完成", category: .download)
}
```

### 示例 3: 错误处理

```swift
func processData() {
    do {
        logDebug("开始处理数据", category: .business)
        
        let data = try loadData()
        let result = try parseData(data)
        
        logInfo("数据处理成功: \(result)", category: .business)
    } catch let error as NSError {
        logError("数据处理失败: \(error.localizedDescription)", category: .business)
        logDebug("错误详情: \(error)", category: .business)
        
        // 严重错误
        if error.code == -1001 {
            logCritical("严重错误: 网络超时", category: .network)
        }
    }
}
```

### 示例 4: 生命周期日志

```swift
class AppDelegate: UIResponder, UIApplicationDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        logInfo("应用启动", category: .lifecycle)
        return true
    }
    
    func applicationDidEnterBackground(_ application: UIApplication) {
        logInfo("应用进入后台", category: .lifecycle)
    }
    
    func applicationWillEnterForeground(_ application: UIApplication) {
        logInfo("应用进入前台", category: .lifecycle)
    }
    
    func applicationWillTerminate(_ application: UIApplication) {
        logWarning("应用即将终止", category: .lifecycle)
    }
}
```

## 📊 日志格式

### 完整格式示例

```
[2025-12-31 09:30:45.123] 🔍 [DEBUG] [Network] [Thread: Main] [NetworkManager.swift:42] Request: GET https://api.example.com/users

[2025-12-31 09:30:45.567] ℹ️ [INFO] [Business] [LoginViewController.swift:89] 用户登录成功

[2025-12-31 09:30:46.123] ⚠️ [WARNING] [Performance] [DataProcessor.swift:156] 数据处理耗时过长: 2.5秒

[2025-12-31 09:30:47.456] ❌ [ERROR] [Network] [APIClient.swift:234] 网络请求失败: timeout
```

### 格式说明

| 部分 | 说明 | 可配置 |
|-----|------|--------|
| `[2025-12-31 09:30:45.123]` | 时间戳 | showTimestamp |
| `🔍 [DEBUG]` | 日志级别 | - |
| `[Network]` | 日志分类 | - |
| `[Thread: Main]` | 线程信息 | showThreadInfo |
| `[NetworkManager.swift:42]` | 文件和行号 | showFileInfo |
| `Request: GET ...` | 日志消息 | - |

## 🎨 最佳实践

### 1. 使用 @autoclosure 优化性能

```swift
// ❌ 不推荐：即使不打印，也会执行字符串拼接
let expensiveData = computeExpensiveData()
logDebug("数据: \(expensiveData)")

// ✅ 推荐：只有在需要时才计算
logDebug("数据: \(computeExpensiveData())")
```

### 2. 选择合适的日志级别

```swift
// 开发阶段
logVerbose("循环索引: \(i)")           // 非常详细的信息
logDebug("进入方法 viewDidLoad")       // 调试信息

// 测试阶段
logInfo("用户点击按钮")                // 重要信息
logWarning("缓存即将满")               // 警告

// 生产阶段
logError("网络请求失败")               // 错误
logCritical("数据库连接丢失")          // 严重错误
```

### 3. 使用合适的分类

```swift
// 根据功能模块选择分类
logDebug("发起 API 请求", category: .network)
logInfo("保存用户数据", category: .database)
logDebug("按钮点击事件", category: .ui)
logWarning("下载速度慢", category: .download)
```

### 4. 在关键位置添加日志

```swift
func importantOperation() {
    logInfo("开始重要操作", category: .business)
    
    defer {
        logInfo("重要操作结束", category: .business)
    }
    
    // 执行操作
    logDebug("步骤 1 完成", category: .business)
    logDebug("步骤 2 完成", category: .business)
}
```

### 5. 不要记录敏感信息

```swift
// ❌ 不要记录密码、Token 等敏感信息
logDebug("密码: \(password)")
logDebug("Token: \(authToken)")

// ✅ 记录脱敏信息
logDebug("用户名: \(username)")
logDebug("Token 长度: \(authToken.count)")
```

## ⚠️ 注意事项

1. **避免过度日志**：不要在循环中大量输出日志
2. **注意性能**：使用 @autoclosure 避免不必要的计算
3. **保护隐私**：不要记录密码、Token 等敏感信息
4. **及时清理**：定期清理旧日志文件
5. **分级管理**：开发和生产环境使用不同的日志级别
6. **分类清晰**：根据功能模块选择合适的分类
7. **线程安全**：Logger 已实现线程安全，可在任何线程调用

## 🔧 故障排查

### 问题 1: 日志不显示

**检查项：**
- 确认日志级别设置是否正确
- 检查是否启用了控制台输出
- 验证 minimumLevel 设置

```swift
var config = LoggerConfiguration()
config.minimumLevel = .verbose  // 确保级别足够低
config.enableConsole = true     // 确保启用控制台
Logger.shared.updateConfiguration(config)
```

### 问题 2: 日志文件过大

**解决方案：**
```swift
var config = LoggerConfiguration()
config.maxLogFileSize = 5 * 1024 * 1024  // 减小文件大小
config.maxLogFiles = 3                    // 减少保留文件数
Logger.shared.updateConfiguration(config)
```

### 问题 3: 找不到日志文件

**日志文件位置：**
```
Documents/Logs/log_YYYY-MM-DD_HH-MM-SS.SSS.txt
```

**查看日志文件：**
```swift
let logFiles = Logger.shared.getAllLogFiles()
for file in logFiles {
    print("日志文件: \(file.path)")
}
```

## 🔗 相关文件

- `Logger.swift` - 日志管理器主类
- `LoggerUsageExamples.swift` - 使用示例
- `NetworkManager.swift` - 网络管理器（使用 Logger）
- `DownloadManager.swift` - 下载管理器

## 📚 参考资源

- [Apple OSLog Documentation](https://developer.apple.com/documentation/os/logging)
- [Swift Logging Best Practices](https://swift.org)
