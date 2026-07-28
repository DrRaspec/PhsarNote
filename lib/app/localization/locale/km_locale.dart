import 'package:phsar_note/app/localization/locale_keys.dart';

class KmLocale {
  static const keys = {
    // shell
    LocaleKeys.home: 'ទំព័រដើម',
    LocaleKeys.products: 'ទំនិញ',
    LocaleKeys.markets: 'ទីផ្សារ',
    LocaleKeys.settings: 'ការកំណត់',

    // home
    LocaleKeys.homeSubtitle: 'តម្លៃទីផ្សារនៅថ្ងៃនេះ',
    LocaleKeys.todayActivity: "សកម្មភាពនៅថ្ងៃនេះ",
    LocaleKeys.priceRecordAdded: 'បានបញ្ចូលការចុះបញ្ជាក់តម្លៃ',
    LocaleKeys.priceIncreased: 'ទំនិញឡើងថ្លៃ',
    LocaleKeys.priceDecreased: 'ទំនិញដែលតម្លៃបានធ្លាក់ចុះ',
    LocaleKeys.viewAll: 'មើលទាំងអស់',
    LocaleKeys.favoriteProducts: 'ទំនិញដែលចូលចិត្ត',
    LocaleKeys.manage: 'គ្រប់គ្រង',
    LocaleKeys.cheapestToday: 'តម្លៃទៀបបំផុតថ្ងៃនេះ',
    LocaleKeys.onboardinggTitle: 'ដឹងតម្លៃមុនពេលទិញ',
    LocaleKeys.onboardingSubtitle:
        'ចុះបញ្ជីតម្លៃ និងប្រៀបធៀបទីផ្សារ ទោះបីជាអ្នកមិនមានអ៊ីនធឺណិតក៏ដោយ',
    LocaleKeys.getStarted: 'ចាប់ផ្តើម',
    LocaleKeys.unknownProduct: 'ទំនិញមិនស្គាល់',
    LocaleKeys.unknownMarket: 'ទីផ្សារមិនស្គាល់',
    LocaleKeys.startTrackingPrice: 'ចាប់ផ្តើមតាមដានតម្លៃ',
    LocaleKeys.emptyActivityMessage:
        'ចុះបញ្ជីតម្លៃទំនិញដើម្បីប្រៀបធៀបទីផ្សារ និងមើលការផ្លាស់ប្តូរតាមពេលវេលា',
    LocaleKeys.addFirstPrice: 'បញ្ចូលតម្លៃដំបូង',
    LocaleKeys.setupFavoriteProducts: 'កំណត់ទំនិញដែលចូលចិត្ត',
    LocaleKeys.tryAgain: 'ព្យាយាមម្តងទៀត',
    LocaleKeys.today: 'ថ្ងៃនេះ',
    LocaleKeys.yesterday: 'មុនណាស់',
    LocaleKeys.daysAgo: 'ថ្ងៃមុន',
    LocaleKeys.oneWeekAgo: '1 សប្តាហ៍មុន',
    LocaleKeys.twoWeeksAgo: '2 សប្តាហ៍មុន',
    LocaleKeys.favoritesManagerPageTitle: 'ទំនិញដែលចូលចិត្ត',
    LocaleKeys.manageFavorites: 'គ្រប់គ្រងទំនិញដែលចូលចិត្ត',
    LocaleKeys.noFavoriteProducts:
        'ជ្រើសរើសគ្រប់គ្រងដើម្បីបន្ថែមទំនិញដែលអ្នកពិនិត្យជាញឹកញាប់',
    LocaleKeys.dragFavoritesToChooseDashboardOrder:
        'អាចអាកសារទំនិញដែលចូលចិត្តដើម្បីជ្រើសរើសការតម្លៃរបស់ពួកគេ',
    LocaleKeys.noFavoriteProductsYet: 'មិនទាន់មានទំនិញដែលចូលចិត្តនៅឡើយទេ',
    LocaleKeys.moreProducts: 'ទំនិញច្រើនទៀត',
    LocaleKeys.bestFor: 'ល្អបំផុតសម្រាប់',
    LocaleKeys.of: 'នៃ',
    LocaleKeys.matchingProducts: 'ទំនិញដែលផ្គូផ្គង',
    LocaleKeys.removeFavorite: 'ដកចេញពីទំនិញដែលចូលចិត្ត',
    LocaleKeys.addFavorite: 'បន្ថែមទៅទំនិញដែលចូលចិត្ត',
    LocaleKeys.noPriceYet: 'មិនទាន់មានតម្លៃនៅឡើយទេ',

    // products
    LocaleKeys.addProduct: 'បន្ថែមទំនិញ',
    LocaleKeys.searchProducts: 'ស្វែងរកទំនិញ',
    LocaleKeys.hideCategories: 'លាក់ប្រភេទ',
    LocaleKeys.showCategories: 'បង្ហាញប្រភេទ',
    LocaleKeys.all: 'ទាំងអស់',
    LocaleKeys.favorites: 'ទំនិញដែលចូលចិត្ត',
    LocaleKeys.vegetables: 'បន្លែ',
    LocaleKeys.meat: 'សាច់',
    LocaleKeys.grains: 'ធញ្ញជាតិ',
    LocaleKeys.diary: 'ផលិតផលទឹកដោះគោ',
    LocaleKeys.eggs: 'ស៊ុត',
    LocaleKeys.pantry: 'គ្រឿងទុកក្នុងផ្ទះបាយ',
    LocaleKeys.fruits: 'ផ្លែឈើ',
    LocaleKeys.others: 'ផ្សេងៗ',
    LocaleKeys.seafood: 'អាហារសមុទ្រ',
    LocaleKeys.beverages: 'ភេសជ្ជៈ',
    LocaleKeys.bakery: 'នំប៉័ង និងនំ',

    LocaleKeys.chooseLanguage: 'ជ្រើសរើសភាសា',

    // settings
    LocaleKeys.preferences: 'ចំណូលចិត្ត',
    LocaleKeys.language: 'ភាសា',
    LocaleKeys.appDisplayLanguage: 'ភាសាបង្ហាញរបស់កម្មវិធី',
    LocaleKeys.defaultCurrency: 'រូបិយប័ណ្ណលំនាំដើម',
    LocaleKeys.usedForNewPriceRecords: 'ប្រើសម្រាប់កំណត់ត្រាតម្លៃថ្មី',
    LocaleKeys.appearance: 'រូបរាង',
    LocaleKeys.appearanceSubtitle: 'ភ្លឺ ងងឹត ឬតាមឧបករណ៍',
    LocaleKeys.priceTracking: 'ការតាមដានតម្លៃ',
    LocaleKeys.stablePricePeriod: 'រយៈពេលសុពលភាពតម្លៃ',
    LocaleKeys.considerPriceOutdatedAfter: 'ចាត់ទុកតម្លៃថាហួសកាលកំណត់ក្រោយ',
    LocaleKeys.yourData: 'ទិន្នន័យរបស់អ្នក',
    LocaleKeys.exportData: 'នាំចេញទិន្នន័យ',
    LocaleKeys.saveCopyOfRecords: 'រក្សាទុកច្បាប់ចម្លងកំណត់ត្រារបស់អ្នក',
    LocaleKeys.importData: 'នាំចូលទិន្នន័យ',
    LocaleKeys.restoreExportedFile: 'ស្ដារពីឯកសារដែលបាននាំចេញ',
    LocaleKeys.about: 'អំពី',
    LocaleKeys.aboutPhsarNote: 'អំពី PhsarNote',
    LocaleKeys.appInformationAndLicenses: 'ព័ត៌មានកម្មវិធី និងអាជ្ញាបណ្ណ',
    LocaleKeys.privacyAndStorage: 'ឯកជនភាព និងការផ្ទុក',
    LocaleKeys.dataStaysOnDevice: 'ទិន្នន័យរបស់អ្នកស្ថិតនៅលើឧបករណ៍នេះ',
    LocaleKeys.system: 'តាមប្រព័ន្ធ',
    LocaleKeys.light: 'ភ្លឺ',
    LocaleKeys.dark: 'ងងឹត',
    LocaleKeys.days: 'ថ្ងៃ',
    LocaleKeys.cambodianRiel: 'រៀលខ្មែរ (KHR)',
    LocaleKeys.usDollar: 'ដុល្លារអាមេរិក (USD)',
    LocaleKeys.settingNotSaved: 'មិនបានរក្សាទុកការកំណត់',
    LocaleKeys.settingSaveFailedMessage:
        'សូមពិនិត្យទំហំផ្ទុករបស់ឧបករណ៍ ហើយព្យាយាមម្តងទៀត។',
    LocaleKeys.optionAvailableSoon: 'ជម្រើសនេះនឹងមានក្នុងពេលឆាប់ៗនេះ។',
    LocaleKeys.offlineMarketPriceTracking:
        'តាមដានតម្លៃទីផ្សារដោយមិនប្រើអ៊ីនធឺណិត។',
    LocaleKeys.exportReady: 'ការបម្រុងទុករួចរាល់',
    LocaleKeys.exportReadyMessage:
        'ជ្រើសរើសទីតាំងរក្សាទុក ឬចែករំលែកឯកសារបម្រុងទុក។',
    LocaleKeys.exportFailed: 'ការនាំចេញបរាជ័យ',
    LocaleKeys.exportFailedMessage: 'មិនអាចបង្កើតឯកសារបម្រុងទុកបានទេ។',
    LocaleKeys.replaceLocalData: 'ជំនួសទិន្នន័យក្នុងឧបករណ៍?',
    LocaleKeys.importWarning:
        'ការនាំចូលឯកសារនេះនឹងជំនួសទំនិញ ទីផ្សារ តម្លៃ និងការកំណត់ទាំងអស់នៅលើឧបករណ៍នេះ។',
    LocaleKeys.cancel: 'បោះបង់',
    LocaleKeys.restore: 'ស្ដារ',
    LocaleKeys.importComplete: 'ការនាំចូលបានបញ្ចប់',
    LocaleKeys.importCompleteMessage:
        'ឯកសារបម្រុងទុករបស់អ្នកត្រូវបានស្ដារដោយជោគជ័យ។',
    LocaleKeys.importFailed: 'ការនាំចូលបរាជ័យ',
    LocaleKeys.importFailedMessage:
        'ជ្រើសរើសឯកសារបម្រុងទុក JSON របស់ PhsarNote ដែលត្រឹមត្រូវ ហើយព្យាយាមម្តងទៀត។',

    // about
    LocaleKeys.aboutTagline: 'កំណត់ត្រាតម្លៃទំនិញដែលប្រើបានដោយគ្មានអ៊ីនធឺណិត',
    LocaleKeys.aboutDescription:
        'PhsarNote គឺជាកម្មវិធីទូរសព្ទដែលប្រើបានដោយគ្មានអ៊ីនធឺណិត ដើម្បីជួយអ្នកប្រើប្រាស់កត់ត្រាតម្លៃទំនិញ ប្រៀបធៀបការផ្លាស់ប្តូរតម្លៃ និងចងចាំទីកន្លែងដែលបានរកឃើញទំនិញ។',
    LocaleKeys.developer: 'អ្នកអភិវឌ្ឍន៍',
    LocaleKeys.mobileApplicationDeveloper: 'អ្នកអភិវឌ្ឍន៍កម្មវិធីទូរសព្ទ',
    LocaleKeys.phnomPenhCambodia: 'ភ្នំពេញ ប្រទេសកម្ពុជា',
    LocaleKeys.contactAndLinks: 'ទំនាក់ទំនង និងតំណ',
    LocaleKeys.portfolio: 'ស្នាដៃ',
    LocaleKeys.github: 'GitHub',
    LocaleKeys.emailDeveloper: 'អ៊ីមែលទៅអ្នកអភិវឌ្ឍន៍',
    LocaleKeys.phone: 'ទូរសព្ទ',
    LocaleKeys.legal: 'ព័ត៌មានផ្លូវច្បាប់',
    LocaleKeys.privacyPolicy: 'គោលការណ៍ឯកជនភាព',
    LocaleKeys.privacyPolicySubtitle:
        'របៀបដែល PhsarNote គ្រប់គ្រងព័ត៌មានរបស់អ្នក',
    LocaleKeys.openSourceLicences: 'អាជ្ញាបណ្ណប្រភពបើកចំហ',
    LocaleKeys.openSourceLicencesSubtitle:
        'បណ្ណាល័យ និងកម្មវិធីដែល PhsarNote បានប្រើ',
    LocaleKeys.madeInCambodia: 'បង្កើតនៅប្រទេសកម្ពុជា',
    LocaleKeys.version: 'កំណែ',
    LocaleKeys.couldNotOpenLink: 'មិនអាចបើកតំណបាន',
    LocaleKeys.tryAgainLater: 'សូមព្យាយាមម្តងទៀតនៅពេលក្រោយ។',
    LocaleKeys.privacyPolicyUnavailable: 'មិនទាន់មានគោលការណ៍ឯកជនភាព',
    LocaleKeys.privacyPolicyUnavailableMessage:
        'ទំព័រគោលការណ៍ឯកជនភាពមិនទាន់ត្រូវបានបន្ថែមនៅឡើយទេ។',
  };
}
