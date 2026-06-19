import Foundation
import SwiftData
import UIKit

final class DataExportService {
    static let shared = DataExportService()
    private init() {}

    func exportCSV(cycles: [Cycle], logs: [DailyLog]) -> URL? {
        var csv = "日期,类型,周期天数,经期天数,心情,症状,体重(kg),体温(C),白带,同房,备注\n"

        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"

        for cycle in cycles.sorted(by: { $0.startDate < $1.startDate }) {
            let length = cycle.cycleLength.map { "\($0)" } ?? "-"
            let period = cycle.periodLength.map { "\($0)" } ?? "-"
            csv += "\(dateFormatter.string(from: cycle.startDate)),周期开始,\(length),\(period),,,,,,\n"
            if let end = cycle.endDate {
                csv += "\(dateFormatter.string(from: end)),周期结束,,,,,,,,\n"
            }
        }

        csv += "\n"

        for log in logs.sorted(by: { $0.date < $1.date }) {
            let date = dateFormatter.string(from: log.date)
            let mood = log.mood?.rawValue ?? ""
            let symptoms = log.symptoms.map(\.rawValue).joined(separator: ";")
            let weight = log.weight.map { String(format: "%.1f", $0) } ?? ""
            let temp = log.temperature.map { String(format: "%.2f", $0) } ?? ""
            let discharge = log.discharge?.rawValue ?? ""
            let sex = log.hadSex ? "是" : ""
            let notes = log.notes?.replacingOccurrences(of: ",", with: "，") ?? ""

            csv += "\(date),日记,,,\(mood),\(symptoms),\(weight),\(temp),\(discharge),\(sex),\(notes)\n"
        }

        let fileName = "Luna_Export_\(dateFormatter.string(from: Date())).csv"
        let fileURL = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)

        do {
            try csv.write(to: fileURL, atomically: true, encoding: .utf8)
            return fileURL
        } catch {
            return nil
        }
    }

    func exportPDF(cycles: [Cycle], logs: [DailyLog], settings: UserSettings) -> URL? {
        let pageWidth: CGFloat = 595.2
        let pageHeight: CGFloat = 841.8
        let margin: CGFloat = 50

        let pdfRenderer = UIGraphicsPDFRenderer(bounds: CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight))

        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"

        let data = pdfRenderer.pdfData { context in
            context.beginPage()
            var yPos: CGFloat = margin

            let titleAttr: [NSAttributedString.Key: Any] = [
                .font: UIFont.boldSystemFont(ofSize: 22),
                .foregroundColor: UIColor.black
            ]
            let headerAttr: [NSAttributedString.Key: Any] = [
                .font: UIFont.boldSystemFont(ofSize: 14),
                .foregroundColor: UIColor.darkGray
            ]
            let bodyAttr: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 11),
                .foregroundColor: UIColor.black
            ]

            let title = "Luna - 健康数据报告"
            (title as NSString).draw(at: CGPoint(x: margin, y: yPos), withAttributes: titleAttr)
            yPos += 36

            let dateStr = "导出日期：\(dateFormatter.string(from: Date()))"
            (dateStr as NSString).draw(at: CGPoint(x: margin, y: yPos), withAttributes: bodyAttr)
            yPos += 30

            ("周期设置：\(settings.cycleLength) 天周期，\(settings.periodLength) 天经期" as NSString).draw(at: CGPoint(x: margin, y: yPos), withAttributes: bodyAttr)
            yPos += 24

            ("已记录周期数：\(cycles.filter { $0.endDate != nil }.count)" as NSString).draw(at: CGPoint(x: margin, y: yPos), withAttributes: bodyAttr)
            yPos += 24

            ("日记条数：\(logs.count)" as NSString).draw(at: CGPoint(x: margin, y: yPos), withAttributes: bodyAttr)
            yPos += 40

            ("周期记录" as NSString).draw(at: CGPoint(x: margin, y: yPos), withAttributes: headerAttr)
            yPos += 24

            for cycle in cycles.sorted(by: { $0.startDate < $1.startDate }).suffix(12) {
                if yPos > pageHeight - margin - 30 {
                    context.beginPage()
                    yPos = margin
                }
                let endStr = cycle.endDate.map { dateFormatter.string(from: $0) } ?? "进行中"
                let length = cycle.cycleLength.map { "\($0)天" } ?? "-"
                let line = "\(dateFormatter.string(from: cycle.startDate)) ~ \(endStr)  (\(length))"
                (line as NSString).draw(at: CGPoint(x: margin + 10, y: yPos), withAttributes: bodyAttr)
                yPos += 18
            }
        }

        let fileName = "Luna_Report_\(dateFormatter.string(from: Date())).pdf"
        let fileURL = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)

        do {
            try data.write(to: fileURL)
            return fileURL
        } catch {
            return nil
        }
    }
}
