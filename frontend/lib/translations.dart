/// Centralized English ('en') and Hindi ('hi') UI strings.
/// Every label, button, validation error, and status message lives here.
class AppTranslations {
  static String t(String lang, String key, {Map<String, String>? params}) {
    final map = _strings[lang] ?? _strings['en']!;
    String value = map[key] ?? _strings['en']![key] ?? key;
    if (params != null) {
      params.forEach((k, v) {
        value = value.replaceAll('{$k}', v);
      });
    }
    return value;
  }

  static const Map<String, Map<String, String>> _strings = {
    'en': {
      'app_name': 'SchemeFinder',
      'lang_toggle_label': 'हिंदी',
      'lang_toggle_semantics': 'Switch language to Hindi',
      'font_decrease_semantics': 'Decrease text size',
      'font_increase_semantics': 'Increase text size',
      'font_scale_label': '{percent}%',
      'mock_badge': 'DEMO MODE',

      // Home / Hero
      'hero_badge': 'Citizen Benefit Discovery',
      'hero_headline': 'Never miss a government benefit',
      'hero_subtitle':
          'Answer a few simple questions to find Central and State government schemes, scholarships, pensions, and subsidies you actually qualify for.',
      'check_eligibility_btn': 'Check my eligibility',
      'view_saved_results_btn': 'View last saved results ({count})',
      'trust_1_title': 'Live from official sites',
      'trust_1_desc': 'Searches verified .gov.in and .nic.in portals in real time.',
      'trust_2_title': '100% Free for citizens',
      'trust_2_desc': 'No fees, no middlemen, and direct links to apply.',
      'trust_3_title': 'Hindi supported',
      'trust_3_desc': 'Use the app or speak your situation in Hindi or English.',

      // Form
      'form_title': 'Tell us about yourself',
      'form_subtitle': 'We use these details only to match you with eligible schemes.',
      'back_btn': 'Back',
      'age_label': 'Age (in years)',
      'age_hint': 'e.g. 24',
      'age_error': 'Please enter a valid age between 1 and 100.',
      'gender_label': 'Gender',
      'marital_label': 'Marital Status',
      'state_label': 'State / Union Territory',
      'area_label': 'Area of Residence',
      'education_label': 'Highest Education',
      'income_label': 'Annual Family Income',
      'bpl_label': 'Ration Card / BPL Status',
      'category_label': 'Social Category',
      'occupation_label': 'Primary Occupation',
      'disability_label': 'Person with Disability (PwD)?',
      'disability_subtitle': 'Includes additional central & state disability benefits',
      'description_label': 'Describe your situation in your own words (optional)',
      'description_hint':
          'Example: I am a 2nd year B.Tech student from a farming family needing help with college fees...',
      'mic_listen_hi': 'Speak (Hindi)',
      'mic_listen_en': 'Speak (English)',
      'mic_listening': 'Listening... Tap to stop',
      'mic_denied': 'Microphone permission was denied. Please type your details instead.',
      'find_schemes_btn': 'Find my schemes',

      // Gender options
      'gender_male': 'Male',
      'gender_female': 'Female',
      'gender_other': 'Other',
      'gender_prefer_not': 'Prefer not to say',

      // Marital status options
      'marital_single': 'Unmarried / Single',
      'marital_married': 'Married',
      'marital_widowed': 'Widowed',
      'marital_divorced': 'Divorced / Separated',

      // Area of residence options
      'area_rural': 'Rural (Village)',
      'area_urban': 'Urban (City / Town)',

      // Education options
      'edu_below_10': 'Below 10th',
      'edu_10th': '10th pass',
      'edu_12th': '12th pass',
      'edu_graduate': 'Graduate',
      'edu_postgraduate': 'Postgraduate',
      'edu_diploma': 'Diploma / ITI',

      // Income options
      'inc_below_1': 'Below ₹1 lakh',
      'inc_1_2_5': '₹1 – 2.5 lakh',
      'inc_2_5_5': '₹2.5 – 5 lakh',
      'inc_5_8': '₹5 – 8 lakh',
      'inc_above_8': 'Above ₹8 lakh',

      // Ration card / BPL options
      'bpl_yes': 'BPL / Antyodaya Card Holder',
      'bpl_apl': 'APL (Above Poverty Line)',
      'bpl_none': 'No Ration Card / Not Sure',

      // Category options
      'cat_general': 'General',
      'cat_obc': 'OBC',
      'cat_sc': 'SC',
      'cat_st': 'ST',
      'cat_ews': 'EWS',

      // Occupation options
      'occ_student': 'Student',
      'occ_farmer': 'Farmer',
      'occ_unemployed': 'Unemployed',
      'occ_self_employed': 'Self-employed',
      'occ_salaried': 'Salaried',
      'occ_homemaker': 'Homemaker',
      'occ_senior': 'Senior citizen',
      'occ_entrepreneur': 'Entrepreneur',

      // Loading Screen
      'loading_title': 'Finding your best schemes',
      'loading_step_1': 'Searching official government websites...',
      'loading_step_2': 'Reading scheme pages...',
      'loading_step_3': 'Checking your eligibility...',
      'loading_step_4': 'Preparing your results...',
      'server_waking_notice':
          'Server is waking up, please wait... Free cloud servers can take up to 30 seconds on the first search.',

      // Error & Empty States
      'error_title': 'Something went wrong',
      'try_again_btn': 'Try again',
      'edit_details_btn': 'Edit my details',
      'empty_title': 'No matching schemes found',
      'empty_subtitle':
          'Try clearing some filters or adjusting your details to broaden your search.',
      'clear_filters_btn': 'Reset all filters',

      // Results Screen
      'results_summary': 'We found {count} schemes for you',
      'results_filtered_summary': 'Showing {shown} of {total} schemes',
      'share_btn': 'Share results',
      'new_search_btn': 'Edit details',
      'filter_all': 'All',
      'filter_central': 'Central',
      'filter_state': 'State',
      'cat_filter_education': 'Education',
      'cat_filter_health': 'Health',
      'cat_filter_agriculture': 'Agriculture',
      'cat_filter_business': 'Business',
      'cat_filter_women': 'Women',
      'cat_filter_housing': 'Housing',
      'cat_filter_pension': 'Pension',
      'sort_label': 'Sort by:',
      'sort_best_match': 'Best match',
      'sort_nearest_deadline': 'Nearest deadline',

      // Scheme Card & Details Sheet
      'match_score_label': '{score}% Match',
      'deadline_prefix': 'Deadline:',
      'no_fixed_deadline': 'No fixed deadline',
      'urgent_deadline_tag': 'Closing soon',
      'view_details_btn': 'View details',
      'apply_official_btn': 'Apply on official site',
      'find_csc_btn': 'Find nearest CSC / Jan Seva Kendra',
      'find_csc_subtitle': 'Get help applying at a nearby Common Service Centre',
      'official_source_badge': 'Official .gov.in source',
      'unverified_source_badge': 'Unverified source - check carefully',
      'why_you_qualify': 'Why you qualify',
      'eligibility_criteria': 'Eligibility criteria',
      'benefits_heading': 'Benefits',
      'documents_checklist': 'Required documents checklist',
      'documents_saved_hint': 'Tick documents as you gather them (saved automatically)',
      'last_verified_label': 'Last verified:',
      'source_domain_label': 'Source domain:',
      'close_btn': 'Close',
      'url_launch_error': 'Could not open browser. Please visit: {url}',

      // Disclaimer & Share
      'persistent_disclaimer':
          'Information is fetched live from official websites. Always confirm eligibility and deadlines on the official site before applying.',
      'share_header': 'My Eligible Government Schemes (found via SchemeFinder):',
      'share_footer': 'Always verify details on the official portal before applying.',
    },
    'hi': {
      'app_name': 'SchemeFinder',
      'lang_toggle_label': 'English',
      'lang_toggle_semantics': 'भाषा बदलकर अंग्रेज़ी करें',
      'font_decrease_semantics': 'अक्षर का आकार घटाएं',
      'font_increase_semantics': 'अक्षर का आकार बढ़ाएं',
      'font_scale_label': '{percent}%',
      'mock_badge': 'डेमो मोड',

      // Home / Hero
      'hero_badge': 'सरकारी योजना खोजक',
      'hero_headline': 'कोई भी सरकारी लाभ न चूकें',
      'hero_subtitle':
          'कुछ आसान सवालों के जवाब दें और जानें कि आप किन केंद्र और राज्य सरकारी योजनाओं, छात्रवृत्ति, पेंशन और सब्सिडी के पात्र हैं।',
      'check_eligibility_btn': 'अपनी पात्रता जांचें',
      'view_saved_results_btn': 'पिछले सहेजे गए परिणाम देखें ({count})',
      'trust_1_title': 'सीधे आधिकारिक वेबसाइटों से',
      'trust_1_desc': 'सत्यापित .gov.in और .nic.in पोर्टल से ताज़ा जानकारी।',
      'trust_2_title': 'नागरिकों के लिए बिल्कुल निःशुल्क',
      'trust_2_desc': 'कोई शुल्क नहीं, कोई बिचौलिया नहीं, आवेदन का सीधा लिंक।',
      'trust_3_title': 'हिंदी में उपलब्ध',
      'trust_3_desc': 'ऐप का उपयोग करें या अपनी स्थिति हिंदी या अंग्रेज़ी में बोलकर बताएं।',

      // Form
      'form_title': 'अपने बारे में बताएं',
      'form_subtitle': 'हम इस जानकारी का उपयोग केवल आपके लिए सही योजनाएं खोजने के लिए करते हैं।',
      'back_btn': 'पीछे',
      'age_label': 'आयु (वर्षों में)',
      'age_hint': 'जैसे 24',
      'age_error': 'कृपया 1 से 100 के बीच सही आयु दर्ज करें।',
      'gender_label': 'लिंग',
      'marital_label': 'वैवाहिक स्थिति',
      'state_label': 'राज्य / केंद्र शासित प्रदेश',
      'area_label': 'निवास क्षेत्र',
      'education_label': 'उच्चतम शिक्षा',
      'income_label': 'वार्षिक पारिवारिक आय',
      'bpl_label': 'राशन कार्ड / बीपीएल स्थिति',
      'category_label': 'सामाजिक वर्ग (श्रेणी)',
      'occupation_label': 'मुख्य व्यवसाय / पेशा',
      'disability_label': 'क्या आप दिव्यांग (PwD) हैं?',
      'disability_subtitle': 'इसमें केंद्र और राज्य के विशेष दिव्यांग लाभ शामिल हैं',
      'description_label': 'अपनी स्थिति अपने शब्दों में बताएं (वैकल्पिक)',
      'description_hint':
          'उदाहरण: मैं एक किसान परिवार से बी.टेक द्वितीय वर्ष का छात्र हूं और कॉलेज की फीस के लिए सहायता चाहता हूं...',
      'mic_listen_hi': 'हिंदी में बोलें',
      'mic_listen_en': 'अंग्रेज़ी में बोलें',
      'mic_listening': 'सुन रहे हैं... रोकने के लिए दबाएं',
      'mic_denied': 'माइक्रोफ़ोन की अनुमति नहीं मिली। कृपया टाइप करके लिखें।',
      'find_schemes_btn': 'मेरी योजनाएं खोजें',

      // Gender options
      'gender_male': 'पुरुष',
      'gender_female': 'महिला',
      'gender_other': 'अन्य',
      'gender_prefer_not': 'नहीं बताना चाहते',

      // Marital status options
      'marital_single': 'अविवाहित',
      'marital_married': 'विवाहित',
      'marital_widowed': 'विधवा / विधुर',
      'marital_divorced': 'तलाकशुदा / अलग',

      // Area of residence options
      'area_rural': 'ग्रामीण (गाँव)',
      'area_urban': 'शहरी (शहर / कस्बा)',

      // Education options
      'edu_below_10': '10वीं से कम',
      'edu_10th': '10वीं पास',
      'edu_12th': '12वीं पास',
      'edu_graduate': 'स्नातक (Graduate)',
      'edu_postgraduate': 'परास्नातक (Postgraduate)',
      'edu_diploma': 'डिप्लोमा / आईटीआई',

      // Income options
      'inc_below_1': '₹1 लाख से कम',
      'inc_1_2_5': '₹1 – 2.5 लाख',
      'inc_2_5_5': '₹2.5 – 5 लाख',
      'inc_5_8': '₹5 – 8 लाख',
      'inc_above_8': '₹8 लाख से अधिक',

      // Ration card / BPL options
      'bpl_yes': 'बीपीएल (BPL) / अंत्योदय कार्ड धारक',
      'bpl_apl': 'एपीएल (APL)',
      'bpl_none': 'राशन कार्ड नहीं / पता नहीं',

      // Category options
      'cat_general': 'सामान्य (General)',
      'cat_obc': 'ओबीसी (OBC)',
      'cat_sc': 'अनुसूचित जाति (SC)',
      'cat_st': 'अनुसूचित जनजाति (ST)',
      'cat_ews': 'आर्थिक रूप से कमजोर (EWS)',

      // Occupation options
      'occ_student': 'छात्र / छात्रा',
      'occ_farmer': 'किसान',
      'occ_unemployed': 'बेरोज़गार',
      'occ_self_employed': 'स्व-रोज़गार',
      'occ_salaried': 'वेतनभोगी (नौकरी)',
      'occ_homemaker': 'गृहिणी',
      'occ_senior': 'वरिष्ठ नागरिक',
      'occ_entrepreneur': 'उद्यमी (व्यापारी)',

      // Loading Screen
      'loading_title': 'आपके लिए सर्वोत्तम योजनाएं खोजी जा रही हैं',
      'loading_step_1': 'आधिकारिक सरकारी वेबसाइटें खोजी जा रही हैं...',
      'loading_step_2': 'योजना के पृष्ठ पढ़े जा रहे हैं...',
      'loading_step_3': 'आपकी पात्रता की जांच की जा रही हैं...',
      'loading_step_4': 'आपके परिणाम तैयार किए जा रहे हैं...',
      'server_waking_notice':
          'सर्वर चालू हो रहा है, कृपया प्रतीक्षा करें... पहली खोज में 30 सेकंड तक लग सकते हैं।',

      // Error & Empty States
      'error_title': 'कुछ गड़बड़ हो गई',
      'try_again_btn': 'पुनः प्रयास करें',
      'edit_details_btn': 'विवरण बदलें',
      'empty_title': 'कोई मेल खाती योजना नहीं मिली',
      'empty_subtitle':
          'अधिक योजनाएं देखने के लिए कुछ फ़िल्टर हटाएं या अपना विवरण बदलें।',
      'clear_filters_btn': 'सभी फ़िल्टर हटाएं',

      // Results Screen
      'results_summary': 'हमें आपके लिए {count} योजनाएं मिलीं',
      'results_filtered_summary': '{total} में से {shown} योजनाएं दिख रही हैं',
      'share_btn': 'परिणाम साझा करें',
      'new_search_btn': 'विवरण बदलें',
      'filter_all': 'सभी',
      'filter_central': 'केंद्र सरकार',
      'filter_state': 'राज्य सरकार',
      'cat_filter_education': 'शिक्षा',
      'cat_filter_health': 'स्वास्थ्य',
      'cat_filter_agriculture': 'कृषि',
      'cat_filter_business': 'व्यापार',
      'cat_filter_women': 'महिला',
      'cat_filter_housing': 'आवास',
      'cat_filter_pension': 'पेंशन',
      'sort_label': 'क्रम:',
      'sort_best_match': 'सर्वश्रेष्ठ मिलान',
      'sort_nearest_deadline': 'निकटतम अंतिम तिथि',

      // Scheme Card & Details Sheet
      'match_score_label': '{score}% मिलान',
      'deadline_prefix': 'अंतिम तिथि:',
      'no_fixed_deadline': 'कोई निश्चित अंतिम तिथि नहीं',
      'urgent_deadline_tag': 'जल्द समाप्त',
      'view_details_btn': 'विवरण देखें',
      'apply_official_btn': 'आधिकारिक साइट पर आवेदन करें',
      'find_csc_btn': 'नज़दीकी CSC / जन सेवा केंद्र खोजें',
      'find_csc_subtitle': 'आवेदन में सहायता के लिए पास का कॉमन सर्विस सेंटर देखें',
      'official_source_badge': 'आधिकारिक .gov.in स्रोत',
      'unverified_source_badge': 'असत्यापित स्रोत - सावधानी से जांचें',
      'why_you_qualify': 'आप क्यों पात्र हैं',
      'eligibility_criteria': 'पात्रता शर्तें',
      'benefits_heading': 'मिलने वाले लाभ',
      'documents_checklist': 'आवश्यक दस्तावेज़ों की सूची',
      'documents_saved_hint': 'दस्तावेज़ तैयार होने पर टिक करें (स्वतः सहेजा जाएगा)',
      'last_verified_label': 'अंतिम सत्यापन:',
      'source_domain_label': 'स्रोत डोमेन:',
      'close_btn': 'बंद करें',
      'url_launch_error': 'ब्राउज़र नहीं खुल सका। कृपया इस लिंक पर जाएं: {url}',

      // Disclaimer & Share
      'persistent_disclaimer':
          'जानकारी सीधे आधिकारिक वेबसाइटों से ली गई है। आवेदन करने से पहले आधिकारिक साइट पर पात्रता और अंतिम तिथि की पुष्टि अवश्य करें।',
      'share_header': 'मेरी पात्र सरकारी योजनाएं (SchemeFinder द्वारा खोजा गया):',
      'share_footer': 'आवेदन करने से पहले आधिकारिक वेबसाइट पर विवरण अवश्य जांचें।',
    },
  };

  /// Complete list of all 28 Indian States and 8 Union Territories.
  static const List<String> indianStatesAndUTs = [
    'Andaman and Nicobar Islands',
    'Andhra Pradesh',
    'Arunachal Pradesh',
    'Assam',
    'Bihar',
    'Chandigarh',
    'Chhattisgarh',
    'Dadra and Nagar Haveli and Daman and Diu',
    'Delhi',
    'Goa',
    'Gujarat',
    'Haryana',
    'Himachal Pradesh',
    'Jammu and Kashmir',
    'Jharkhand',
    'Karnataka',
    'Kerala',
    'Ladakh',
    'Lakshadweep',
    'Madhya Pradesh',
    'Maharashtra',
    'Manipur',
    'Meghalaya',
    'Mizoram',
    'Nagaland',
    'Odisha',
    'Puducherry',
    'Punjab',
    'Rajasthan',
    'Sikkim',
    'Tamil Nadu',
    'Telangana',
    'Tripura',
    'Uttar Pradesh',
    'Uttarakhand',
    'West Bengal',
  ];
}