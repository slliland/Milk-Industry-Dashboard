//  TranslationService.swift
//  SaaSDashboard
//
//  Created by Yujian Song on 5/30/25.
//  Updated 06/xx/25 – added channelMap + full regionMap

import Foundation

struct TranslationService {
    static let shared = TranslationService()

    private let brandMap: [String: String] = [
        "高端奶": "High-End Milk",
        "蒙牛":   "Mengniu",
        "伊利":   "Yili",
        "三元":   "Sanyuan",
        "新希望": "New Hope",
        "光明":   "Bright",
        "完达山": "Wondersun",
        "银桥":   "Silver Bridge",
        "天友":   "Tianyou",
        "辉山":   "Huishan",
        "维维":   "Vivi",
        "雀巢":   "Nestlé"
    ]

    private let regionMap: [String: String] = [
        "全国":               "Nationwide",
        "全国－现代渠道":     "Nationwide – Modern Channel",
        "全国－传统渠道":     "Nationwide – Traditional Channel",
        "全国-大卖场":        "Nationwide – Hypermarket",
        "全国-超市":          "Nationwide – Supermarket",
        "全国-小型超市":      "Nationwide – Small Supermarket",
        "全国Ａ城市":        "Nationwide A City",
        "全国Ａ城市－现代渠道":"Nationwide A City – Modern",
        "全国Ａ城市－传统渠道":"Nationwide A City – Traditional",
        "全国B城市":         "Nationwide B City",
        "全国C城市":         "Nationwide C City",
        "全国D城市":         "Nationwide D City",
        "全国城市":          "Nationwide Urban",
        "全国城市－现代渠道":"Nationwide Urban – Modern",
        "全国城市－传统渠道":"Nationwide Urban – Traditional",
        "全国乡镇":          "Nationwide Towns",
        "中心城市（北上广成总和）":"Core Cities (Beijing/Shanghai/Guangzhou/Chengdu)",
        "北京":               "Beijing",
        "北京－现代渠道":     "Beijing – Modern",
        "北京－传统渠道":     "Beijing – Traditional",
        "上海":               "Shanghai",
        "上海－现代渠道":     "Shanghai – Modern",
        "上海－传统渠道":     "Shanghai – Traditional",
        "广州":               "Guangzhou",
        "广州－现代渠道":     "Guangzhou – Modern",
        "广州－传统渠道":     "Guangzhou – Traditional",
        "广东":               "Guangdong",
        "广东-现代渠道":      "Guangdong – Modern",
        "广东-传统渠道":      "Guangdong – Traditional",
        "江苏":               "Jiangsu",
        "江苏-现代渠道":      "Jiangsu – Modern",
        "浙江":               "Zhejiang",
        "浙江－现代渠道":     "Zhejiang – Modern",
        "浙江-传统渠道":      "Zhejiang – Traditional",
        "安徽":               "Anhui",
        "安徽-现代渠道":      "Anhui – Modern",
        "安徽-传统渠道":      "Anhui – Traditional",
        "河南":               "Henan",
        "河南-现代渠道":      "Henan – Modern",
        "河南-传统渠道":      "Henan – Traditional",
        "湖南":               "Hunan",
        "湖南-现代渠道":      "Hunan – Modern",
        "湖南-传统渠道":      "Hunan – Traditional",
        "湖北":               "Hubei",
        "湖北-现代渠道":      "Hubei – Modern",
        "湖北-传统渠道":      "Hubei – Traditional",
        "川渝":               "Chuan–Yu",
        "四川":               "Sichuan",
        "四川-现代渠道":      "Sichuan – Modern",
        "重庆":               "Chongqing",
        "重庆-现代渠道":      "Chongqing – Modern",
        "重庆-传统渠道":      "Chongqing – Traditional",
        "成都":               "Chengdu",
        "成都－现代渠道":     "Chengdu – Modern",
        "成都－传统渠道":     "Chengdu – Traditional",
        "山西":               "Shanxi",
        "山西-现代渠道":      "Shanxi – Modern",
        "山西-传统渠道":      "Shanxi – Traditional",
        "陕西":               "Shaanxi",
        "陕西-现代渠道":      "Shaanxi – Modern",
        "陕西-传统渠道":      "Shaanxi – Traditional",
        "云贵广":             "Yun–Gui–Guang",
        "云贵广-现代渠道":    "Yun–Gui–Guang – Modern",
        "云贵广-传统渠道":    "Yun–Gui–Guang – Traditional",
        "津冀":               "Tianjin–Hebei",
        "天津":               "Tianjin",
        "天津-现代渠道":      "Tianjin – Modern",
        "河北":               "Hebei",
        "河北-传统渠道":      "Hebei – Traditional",
        "山东":               "Shandong",
        "山东-现代渠道":      "Shandong – Modern",
        "山东-传统渠道":      "Shandong – Traditional",
        "闽赣":               "Fujian–Jiangxi",
        "福建":               "Fujian",
        "福建-现代渠道":      "Fujian – Modern",
        "福建-传统渠道":      "Fujian – Traditional",
        "江西":               "Jiangxi",
        "江西-现代渠道":      "Jiangxi – Modern",
        "江西-传统渠道":      "Jiangxi – Traditional",
        "黑吉":               "Heilongjiang–Jilin",
        "吉林":               "Jilin",
        "吉林-现代渠道":      "Jilin – Modern",
        "吉林-传统渠道":      "Jilin – Traditional",
        "黑龙江":             "Heilongjiang",
        "黑龙江-现代渠道":    "Heilongjiang – Modern",
        "辽宁":               "Liaoning",
        "辽宁-现代渠道":      "Liaoning – Modern",
        "辽宁-传统渠道":      "Liaoning – Traditional"
    ]

    private let monthMap: [String: String] = [
        "MAR": "Mar", "APR": "Apr", "MAY": "May", "JUN": "Jun",
        "JUL": "Jul", "AUG": "Aug", "SEP": "Sep", "OCT": "Oct",
        "NOV": "Nov", "DEC": "Dec"
    ]

    private let channelMap: [String: String] = [
        "All": "All",
        "现代渠道": "Modern Channel",
        "传统渠道": "Traditional Channel"
    ]

    func translateBrand(_ cn: String)  -> String { brandMap[cn] ?? cn }
    func translateRegion(_ cn: String) -> String { regionMap[cn] ?? cn }
    func translateMonth(_ cn: String)  -> String { monthMap[cn.uppercased()] ?? cn }
    func translateChannel(_ cn: String)-> String { channelMap[cn] ?? cn }
}
