//
//  LanguageManager.swift
//  Backgammon tracker
//
//  Created by Alex Mirzikinian on 26/10/2025.
//

import Foundation
import SwiftUI
import Combine

class LanguageManager: ObservableObject {
    static let shared = LanguageManager()
    
    @Published var currentLanguage: String = "en"
    
    private let translations: [String: [String: String]] = [
        "en": [
            "home": "Home",
            "statistics": "Statistics", 
            "expenses": "Expenses",
            "sessions": "Sessions",
            "new_session": "New Session",
            "add_session": "Add Session",
            "edit_session": "Edit Session",
            "delete_session": "Delete Session",
            "session_details": "Session Details",
            "win_amount": "Win Amount",
            "loss_amount": "Loss Amount",
            "game_type": "Game Type",
            "location": "Location",
            "notes": "Notes",
            "date_time": "Date & Time",
            "save": "Save",
            "cancel": "Cancel",
            "delete": "Delete",
            "edit": "Edit",
            "add": "Add",
            "search": "Search",
            "filter": "Filter",
            "all_time": "All Time",
            "this_week": "This Week",
            "this_month": "This Month",
            "total_sessions": "Total Sessions",
            "win_rate": "Win Rate",
            "total_profit": "Total Profit",
            "total_loss": "Total Loss",
            "net_result": "Net Result",
            "best_win": "Best Win",
            "worst_loss": "Worst Loss",
            "average_win": "Average Win",
            "average_loss": "Average Loss",
            "current_streak": "Current Streak",
            "longest_streak": "Longest Streak",
            "settings": "Settings",
            "language": "Language",
            "currency": "Currency",
            "appearance": "Appearance",
            "light_mode": "Light Mode",
            "dark_mode": "Dark Mode",
            "system": "System",
            "colorblind_mode": "Colorblind Mode",
            "data_management": "Data Management",
            "delete_all_data": "Delete All Data",
            "export_data": "Export Data",
            "app_info": "App Info",
            "version": "Version",
            "back": "Back",
            "cash_game": "Cash Game",
            "tournament": "Tournament",
            "sit_and_go": "Sit & Go",
            "multi_table": "Multi Table",
            "online_cash": "Online Cash",
            "online_tournament": "Online Tournament",
            "custom": "Custom",
            "debt": "Debt",
            "add_debt": "Add Debt",
            "edit_debt": "Edit Debt",
            "debt_amount": "Debt Amount",
            "debt_reason": "Debt Reason",
            "debt_type": "Debt Type",
            "paid": "Paid",
            "unpaid": "Unpaid",
            "settlement_date": "Settlement Date",
            "decisions": "Decisions",
            "add_decision": "Add Decision",
            "decision_title": "Decision Title",
            "take_photo": "Take Photo",
            "record_video": "Record Video",
            "photo": "Photo",
            "video": "Video",
            "pending": "Pending",
            "completed": "Completed",
            "expense_amount": "Expense Amount",
            "expense_reason": "Expense Reason",
            "expense_date": "Expense Date",
            "add_expense": "Add Expense",
            "edit_expense": "Edit Expense",
            "delete_expense": "Delete Expense",
            "delete_debt": "Delete Debt",
            "delete_decision": "Delete Decision",
            "confirm_delete": "Are you sure you want to delete this item?",
            "confirm_delete_all": "Are you sure you want to delete all data? This action cannot be undone.",
            "yes": "Yes",
            "no": "No",
            "ok": "OK",
            "error": "Error",
            "success": "Success",
            "data_deleted": "All data has been deleted",
            "session_saved": "Session saved successfully",
            "expense_saved": "Expense saved successfully",
            "debt_saved": "Debt saved successfully",
            "decision_saved": "Decision saved successfully",
            "quick_actions": "Quick Actions",
            "recent_sessions": "Recent Sessions",
            "no_sessions": "No sessions yet",
            "no_sessions_found": "No sessions found",
            "no_expenses": "No expenses yet",
            "no_expenses_found": "No expenses found",
            "no_reason": "No reason provided",
            "select_game_type": "Select Game Type",
            "select_debt_type": "Select Debt Type",
            "custom_game_type": "Custom Game Type",
            "win_loss_chart": "Win/Loss Chart",
            "confirm_delete_all_message": "This will permanently delete all sessions, expenses, debts, and decisions. This action cannot be undone.",
            "wins": "Wins",
            "losses": "Losses",
            "all": "All",
            "total_expenses": "Total Expenses",
            "video_selected": "Video Selected",
            "is_debt": "Is Debt",
            "debt_date": "Debt Date",
            "payment_status": "Payment Status",
            "decision_date": "Decision Date"
        ],
        "hy": [
            "home": "Տուն",
            "statistics": "Վիճակագրություն",
            "expenses": "Ծախսեր",
            "sessions": "Նիստեր",
            "new_session": "Նոր Նիստ",
            "add_session": "Ավելացնել Նիստ",
            "edit_session": "Խմբագրել Նիստ",
            "delete_session": "Ջնջել Նիստ",
            "session_details": "Նիստի Մանրամասներ",
            "win_amount": "Հաղթանակի Գումար",
            "loss_amount": "Պարտության Գումար",
            "game_type": "Խաղի Տեսակ",
            "location": "Վայր",
            "notes": "Նշումներ",
            "date_time": "Ամսաթիվ և Ժամ",
            "save": "Պահպանել",
            "cancel": "Չեղարկել",
            "delete": "Ջնջել",
            "edit": "Խմբագրել",
            "add": "Ավելացնել",
            "search": "Փնտրել",
            "filter": "Զտել",
            "all_time": "Բոլոր Ժամանակներ",
            "this_week": "Այս Շաբաթ",
            "this_month": "Այս Ամիս",
            "total_sessions": "Ընդհանուր Նիստեր",
            "win_rate": "Հաղթանակի Տոկոս",
            "total_profit": "Ընդհանուր Շահույթ",
            "total_loss": "Ընդհանուր Կորուստ",
            "net_result": "Զուտ Արդյունք",
            "best_win": "Լավագույն Հաղթանակ",
            "worst_loss": "Վատագույն Պարտություն",
            "average_win": "Միջին Հաղթանակ",
            "average_loss": "Միջին Պարտություն",
            "current_streak": "Ընթացիկ Սերիա",
            "longest_streak": "Ամենաերկար Սերիա",
            "settings": "Կարգավորումներ",
            "language": "Լեզու",
            "currency": "Արժույթ",
            "appearance": "Արտաքին Տեսք",
            "light_mode": "Բաց Ռեժիմ",
            "dark_mode": "Մուգ Ռեժիմ",
            "system": "Համակարգ",
            "colorblind_mode": "Գունակուրության Ռեժիմ",
            "data_management": "Տվյալների Կառավարում",
            "delete_all_data": "Ջնջել Բոլոր Տվյալները",
            "export_data": "Արտահանել Տվյալները",
            "app_info": "Հավելվածի Տեղեկություն",
            "version": "Տարբերակ",
            "back": "Վերադառնալ",
            "cash_game": "Կանխիկ Խաղ",
            "tournament": "Մրցաշար",
            "sit_and_go": "Sit & Go",
            "multi_table": "Բազմասեղան",
            "online_cash": "Առցանց Կանխիկ",
            "online_tournament": "Առցանց Մրցաշար",
            "custom": "Անհատական",
            "debt": "Պարտք",
            "add_debt": "Ավելացնել Պարտք",
            "edit_debt": "Խմբագրել Պարտք",
            "debt_amount": "Պարտքի Գումար",
            "debt_reason": "Պարտքի Պատճառ",
            "debt_type": "Պարտքի Տեսակ",
            "paid": "Վճարված",
            "unpaid": "Չվճարված",
            "settlement_date": "Վճարման Ամսաթիվ",
            "decisions": "Որոշումներ",
            "add_decision": "Ավելացնել Որոշում",
            "decision_title": "Որոշման Վերնագիր",
            "take_photo": "Լուսանկարել",
            "record_video": "Տեսագրել",
            "photo": "Լուսանկար",
            "video": "Տեսանյութ",
            "pending": "Սպասման մեջ",
            "completed": "Ավարտված",
            "expense_amount": "Ծախսի Գումար",
            "expense_reason": "Ծախսի Պատճառ",
            "expense_date": "Ծախսի Ամսաթիվ",
            "add_expense": "Ավելացնել Ծախս",
            "edit_expense": "Խմբագրել Ծախս",
            "delete_expense": "Ջնջել Ծախս",
            "delete_debt": "Ջնջել Պարտք",
            "delete_decision": "Ջնջել Որոշում",
            "confirm_delete": "Վստա՞հ եք, որ ցանկանում եք ջնջել այս տարրը:",
            "confirm_delete_all": "Վստա՞հ եք, որ ցանկանում եք ջնջել բոլոր տվյալները: Այս գործողությունը չի կարող հետարկվել:",
            "yes": "Այո",
            "no": "Ոչ",
            "ok": "Լավ",
            "error": "Սխալ",
            "success": "Հաջողություն",
            "data_deleted": "Բոլոր տվյալները ջնջվել են",
            "session_saved": "Նիստը հաջողությամբ պահպանվել է",
            "expense_saved": "Ծախսը հաջողությամբ պահպանվել է",
            "debt_saved": "Պարտքը հաջողությամբ պահպանվել է",
            "decision_saved": "Որոշումը հաջողությամբ պահպանվել է",
            "quick_actions": "Արագ Գործողություններ",
            "recent_sessions": "Վերջին Նիստեր",
            "no_sessions": "Դեռ նիստեր չկան",
            "no_sessions_found": "Նիստեր չգտնվեցին",
            "no_expenses": "Դեռ ծախսեր չկան",
            "no_expenses_found": "Ծախսեր չգտնվեցին",
            "no_reason": "Պատճառ չի նշված",
            "select_game_type": "Ընտրել Խաղի Տեսակ",
            "select_debt_type": "Ընտրել Պարտքի Տեսակ",
            "custom_game_type": "Անհատական Խաղի Տեսակ",
            "win_loss_chart": "Հաղթանակ/Պարտություն Գրաֆիկ",
            "confirm_delete_all_message": "Սա կջնջի բոլոր նիստերը, ծախսերը, պարտքերը և որոշումները: Այս գործողությունը չի կարող հետարկվել:",
            "wins": "Հաղթանակներ",
            "losses": "Պարտություններ",
            "all": "Բոլորը",
            "total_expenses": "Ընդհանուր Ծախսեր",
            "video_selected": "Տեսանյութ Ընտրված",
            "is_debt": "Պարտք է",
            "debt_date": "Պարտքի Ամսաթիվ",
            "payment_status": "Վճարման Կարգավիճակ",
            "decision_date": "Որոշման Ամսաթիվ"
        ]
    ]
    
    private let currencyNames: [String: [String: String]] = [
        "en": [
            "USD": "US Dollar",
            "EUR": "Euro",
            "GBP": "British Pound",
            "AED": "UAE Dirham",
            "JPY": "Japanese Yen",
            "CAD": "Canadian Dollar",
            "AUD": "Australian Dollar",
            "CHF": "Swiss Franc",
            "AMD": "Armenian Dram"
        ],
        "hy": [
            "USD": "Ամերիկյան Դոլար",
            "EUR": "Եվրո",
            "GBP": "Բրիտանական Ֆունտ",
            "AED": "ԱՄԷ Դիրհամ",
            "JPY": "Ճապոնական Են",
            "CAD": "Կանադական Դոլար",
            "AUD": "Ավստրալիական Դոլար",
            "CHF": "Շվեյցարական Ֆրանկ",
            "AMD": "Հայկական Դրամ"
        ]
    ]
    
    private init() {
        currentLanguage = UserDefaults.standard.string(forKey: "selectedLanguage") ?? "en"
    }
    
    func localizedString(_ key: String) -> String {
        return translations[currentLanguage]?[key] ?? translations["en"]?[key] ?? key
    }
    
    func localizedCurrencyName(_ currencyCode: String) -> String {
        return currencyNames[currentLanguage]?[currencyCode] ?? currencyNames["en"]?[currencyCode] ?? currencyCode
    }
    
    func localizedDateFormatter() -> DateFormatter {
        let formatter = DateFormatter()
        
        switch currentLanguage {
        case "hy":
            formatter.dateFormat = "d MMM yyyy 'at' h:mm a"
            formatter.locale = Locale(identifier: "hy_AM")
        default:
            formatter.dateFormat = "d MMM yyyy 'at' h:mm a"
            formatter.locale = Locale(identifier: "en_US")
        }
        
        return formatter
    }
    
    func setLanguage(_ language: String) {
        currentLanguage = language
        UserDefaults.standard.set(language, forKey: "selectedLanguage")
    }
}