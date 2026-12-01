import 'package:schemefinder/models/search_request.dart';

import 'models/search_response.dart';

/// Builds realistic mock responses so the app runs offline/without backend.
/// Dynamically adjusts match scores, qualifying reasons, and localization
/// based on [SearchRequest] (including marital status, residence area, and BPL status).
SearchResponse buildMockSearchResponse({
  String language = 'en',
  required SearchRequest request,
}) {
  final isHindi = language == 'hi';
  final now = DateTime.now();
  final urgentDate = now.add(const Duration(days: 7));
  final urgentIso =
      '${urgentDate.year.toString().padLeft(4, '0')}-${urgentDate.month.toString().padLeft(2, '0')}-${urgentDate.day.toString().padLeft(2, '0')}';

  final futureDate = now.add(const Duration(days: 45));
  final futureIso =
      '${futureDate.year.toString().padLeft(4, '0')}-${futureDate.month.toString().padLeft(2, '0')}-${futureDate.day.toString().padLeft(2, '0')}';

  final todayIso =
      '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

  final isWidowed = request.maritalStatus.toLowerCase() == 'widowed';
  final isMarried = request.maritalStatus.toLowerCase() == 'married';
  final isRural = request.residenceArea.toLowerCase() == 'rural';
  final isUrban = request.residenceArea.toLowerCase() == 'urban';
  final isBpl = request.bplStatus.toLowerCase() == 'bpl';

  int clampScore(int value) => value.clamp(25, 99);

  // 1. Scholarship
  int scholarshipScore = 76;
  if (request.occupation.toLowerCase() == 'student') scholarshipScore += 14;
  if (['OBC', 'SC', 'ST', 'EWS'].contains(request.category)) scholarshipScore += 6;
  if (request.incomeRange == 'below_1L' || request.incomeRange == '1-2.5L') {
    scholarshipScore += 5;
  }

  // 2. PM-KISAN
  int kisanScore = 54;
  if (request.occupation.toLowerCase() == 'farmer') kisanScore += 28;
  if (isRural) kisanScore += 10;
  if (isBpl) kisanScore += 4;

  // 3. Women Udyam / Livelihood Scheme
  int womenScore = 58;
  if (request.gender.toLowerCase() == 'female') womenScore += 22;
  if (isWidowed) womenScore += 12;
  if (isMarried) womenScore += 5;
  if (isBpl) womenScore += 4;

  // 4. Ayushman Bharat PM-JAY
  int ayushmanScore = 62;
  if (isBpl) ayushmanScore += 24;
  if (isRural) ayushmanScore += 6;
  if (request.age >= 70) ayushmanScore += 10;

  // 5. PM SVANidhi (Urban street/micro-enterprise support)
  int svanidhiScore = 50;
  if (isUrban) svanidhiScore += 20;
  if (['self_employed', 'entrepreneur'].contains(request.occupation.toLowerCase())) {
    svanidhiScore += 14;
  }

  // 6. Pension (Old Age / Widow / BPL social security)
  int pensionScore = 42;
  if (isWidowed && request.gender.toLowerCase() == 'female') pensionScore += 38;
  if (isBpl) pensionScore += 12;
  if (request.age >= 60) pensionScore += 25;

  // 7. Youth Skill Stipend (non-.gov.in test badge)
  int skillScore = 55;
  if (request.age >= 18 && request.age <= 35) skillScore += 12;
  if (request.occupation.toLowerCase() == 'unemployed') skillScore += 10;

  final mockJson = <String, dynamic>{
    'query_id': 'mock-query-2026',
    'generated_at': now.toUtc().toIso8601String(),
    'schemes': [
      {
        'id': 'pm-scholarship-obc-1',
        'name': isHindi
            ? 'OBC / EBC / DNT छात्रों के लिए पोस्ट मैट्रिक छात्रवृत्ति'
            : 'Post Matric Scholarship for OBC / EBC / DNT Students',
        'level': 'Central',
        'category': 'Education',
        'summary': isHindi
            ? 'मान्यता प्राप्त कॉलेजों या पॉलिटेक्निक में कक्षा 10 के बाद पढ़ने वाले विद्यार्थियों को शुल्क और भत्ते के लिए वित्तीय सहायता।'
            : 'Financial assistance for students studying after Class 10 in recognized colleges, polytechnics, or universities to cover tuition fees and living allowance.',
        'why_you_qualify': [
          if (isHindi)
            'आपकी पारिवारिक आय और श्रेणी (${request.category}) पात्रता मानदंडों से मेल खाते हैं'
          else
            'Your income bracket (${request.incomeRange}) and category (${request.category}) align with scholarship rules',
          if (isRural)
            (isHindi
                ? 'ग्रामीण क्षेत्र (${request.state}) के छात्रों के लिए लाभकारी'
                : 'Helpful for students from rural areas in ${request.state}')
          else
            (isHindi
                ? 'मान्यता प्राप्त उच्च शिक्षा पाठ्यक्रमों के लिए लागू'
                : 'Applicable for post-matriculation higher education courses'),
        ],
        'eligibility': [
          'Must be an Indian citizen belonging to OBC, EBC, or DNT category',
          'Annual family income must not exceed Rs 2.50 lakh from all sources',
          'Must have passed Class 10 and enrolled in a recognized post-matric course',
        ],
        'benefits':
            'Full reimbursement of compulsory non-refundable fees plus academic allowance up to Rs 10,000 per year.',
        'deadline': futureIso,
        'documents_required': [
          'Aadhaar card',
          'Family income certificate issued by Tehsildar',
          'Valid OBC / EBC caste certificate',
          'Previous class marksheet and current fee receipt',
          'Bank passbook linked with Aadhaar',
        ],
        'official_url': 'https://scholarships.gov.in',
        'source_domain': 'scholarships.gov.in',
        'last_verified': todayIso,
        'match_score': clampScore(scholarshipScore),
      },
      {
        'id': 'pm-kisan-samman-2',
        'name': isHindi
            ? 'प्रधानमंत्री किसान सम्मान निधि (PM-KISAN)'
            : 'Pradhan Mantri Kisan Samman Nidhi (PM-KISAN)',
        'level': 'Central',
        'category': 'Agriculture',
        'summary': isHindi
            ? 'भूमिधारक किसान परिवारों को तीन समान किस्तों में ₹6,000 प्रति वर्ष की सीधी आय सहायता।'
            : 'Direct income support of Rs 6,000 per year transferred in three equal installments of Rs 2,000 directly into landholding farmer bank accounts.',
        'why_you_qualify': [
          if (isRural)
            (isHindi
                ? 'आपका ग्रामीण निवास क्षेत्र (${request.state}) कृषि योजनाओं से मेल खाता है'
                : 'Your rural residence area in ${request.state} aligns with agricultural support')
          else
            (isHindi
                ? 'भारत भर के पात्र किसान परिवारों के लिए उपलब्ध'
                : 'Designed for eligible farmer families across India'),
          if (isBpl)
            (isHindi
                ? 'BPL / राशन कार्ड स्थिति होने पर दस्तावेज़ सत्यापन में आसानी'
                : 'BPL / ration status helps streamline household verification'),
        ],
        'eligibility': [
          'Cultivable landholding farmer families as per state land records',
          'Valid bank account seeded with Aadhaar for Direct Benefit Transfer',
          'Institutional landholders and income-tax payers are excluded',
        ],
        'benefits':
            'Rs 6,000 per year paid directly into your bank account in three Rs 2,000 installments every 4 months.',
        'deadline': null,
        'documents_required': [
          'Aadhaar card',
          'Land ownership papers (Khatauni / Jamabandi)',
          'Active savings bank account passbook',
          'Mobile number linked for e-KYC OTP',
        ],
        'official_url': 'https://pmkisan.gov.in',
        'source_domain': 'pmkisan.gov.in',
        'last_verified': todayIso,
        'match_score': clampScore(kisanScore),
      },
      {
        'id': 'lakhpati-didi-mahila-3',
        'name': isHindi
            ? 'मुख्यमंत्री महिला उद्यम प्रोत्साहन योजना'
            : 'Mukhyamantri Mahila Udyam Protsahan Yojana',
        'level': 'State',
        'category': 'Women',
        'summary': isHindi
            ? 'महिला उद्यमियों और स्वयं सहायता समूहों के लिए सब्सिडीयुक्त ऋण और कौशल प्रशिक्षण।'
            : 'Collateral-free subsidized business loans and skill training for women entrepreneurs and Self-Help Group members to start micro-enterprises.',
        'why_you_qualify': [
          if (isWidowed)
            (isHindi
                ? 'विधवा / एकल महिला स्थिति के लिए विशेष प्राथमिकता व सहायता'
                : 'Widowed / single-woman status receives priority livelihood support')
          else if (isMarried)
            (isHindi
                ? 'विवाहित महिला / परिवार की आजीविका बढ़ाने के लिए उपयुक्त'
                : 'Suitable for married women building household enterprise income')
          else
            (isHindi
                ? '${request.state} की महिला आवेदकों के लिए उद्यम सहायता'
                : 'Supports women applicants in ${request.state} starting small ventures'),
          if (isBpl)
            (isHindi
                ? 'BPL परिवारों के लिए अतिरिक्त सब्सिडी लाभ'
                : 'BPL household status matches higher subsidy tiers'),
        ],
        'eligibility': [
          'Applicant must be a woman aged 18 years or older',
          'Permanent resident of the state',
          'Project cost up to Rs 5 lakh for individual women entrepreneurs',
        ],
        'benefits':
            'Low-interest loan up to Rs 5 lakh with 25% to 30% back-end capital subsidy and free entrepreneurship training.',
        'deadline': urgentIso,
        'documents_required': [
          'Aadhaar card and Jan Aadhaar / State residence proof',
          'Passport-size photographs',
          'Simple 1-page business project report',
          'Bank account statement or passbook copy',
        ],
        'official_url': 'https://industries.rajasthan.gov.in',
        'source_domain': 'industries.rajasthan.gov.in',
        'last_verified': todayIso,
        'match_score': clampScore(womenScore),
      },
      {
        'id': 'ayushman-bharat-pmjay-4',
        'name': isHindi
            ? 'आयुष्मान भारत - प्रधानमंत्री जन आरोग्य योजना (PM-JAY)'
            : 'Ayushman Bharat - Pradhan Mantri Jan Arogya Yojana (PM-JAY)',
        'level': 'Central',
        'category': 'Health',
        'summary': isHindi
            ? 'सूचीबद्ध अस्पतालों में प्रति परिवार प्रति वर्ष ₹5 लाख तक का निःशुल्क स्वास्थ्य बीमा।'
            : 'Cashless health insurance cover of Rs 5 lakh per family per year for secondary and tertiary hospitalization across empanelled public and private hospitals.',
        'why_you_qualify': [
          if (isBpl)
            (isHindi
                ? 'आपकी BPL / राशन कार्ड स्थिति PM-JAY पात्रता के मजबूत संकेत देती है'
                : 'Your BPL / ration card status strongly aligns with PM-JAY coverage')
          else
            (isHindi
                ? 'पात्र परिवारों और 70+ वरिष्ठ नागरिकों के लिए स्वास्थ्य सुरक्षा'
                : 'Covers eligible low-income families and seniors aged 70+'),
          if (isRural)
            (isHindi
                ? 'ग्रामीण परिवारों की अस्पताल चिकित्सा सुरक्षा के लिए उपयोगी'
                : 'High impact for rural households managing hospitalization costs'),
        ],
        'eligibility': [
          'Low-income families listed in SECC database or state ration card database',
          'All senior citizens aged 70 years and above regardless of income',
          'Covers pre-existing diseases from day one',
        ],
        'benefits':
            'Up to Rs 5,00,000 free cashless hospital treatment per family every year including medicines, diagnostics, and 15 days post-hospitalization care.',
        'deadline': null,
        'documents_required': [
          'Aadhaar card for e-KYC',
          'Ration card or PM-JAY family letter',
          'Mobile number for Ayushman card download',
        ],
        'official_url': 'https://beneficiary.nha.gov.in',
        'source_domain': 'beneficiary.nha.gov.in',
        'last_verified': todayIso,
        'match_score': clampScore(ayushmanScore),
      },
      {
        'id': 'pm-svanidhi-business-5',
        'name': isHindi
            ? 'पीएम स्वनिधि योजना (PM SVANidhi)'
            : 'PM Street Vendor AtmaNirbhar Nidhi (PM SVANidhi)',
        'level': 'Central',
        'category': 'Business',
        'summary': isHindi
            ? 'स्ट्रीट वेंडर्स और छोटे स्वरोज़गारियों के लिए ₹10,000 से ₹50,000 तक कार्यशील पूंजी ऋण।'
            : 'Affordable working capital micro-loans starting at Rs 10,000 up to Rs 50,000 with 7% interest subsidy for street vendors and small self-employed workers.',
        'why_you_qualify': [
          if (isUrban)
            (isHindi
                ? 'शहरी क्षेत्र के निवासियों और छोटे व्यापारियों के लिए विशेष रूप से प्रासंगिक'
                : 'Particularly relevant for urban residents and micro-vendors'),
          if (isHindi)
            'बिना गारंटी कार्यशील पूंजी और डिजिटल लेनदेन पर कैशबैक'
          else
            'Supports working capital needs without collateral plus UPI cashback',
        ],
        'eligibility': [
          'Street vendors, hawkers, or small stall operators in urban/peri-urban areas',
          'Must hold a Certificate of Vending or Letter of Recommendation from ULB',
        ],
        'benefits':
            'Collateral-free working capital loan (Rs 10,000 -> Rs 20,000 -> Rs 50,000), 7% annual interest subsidy, and up to Rs 1,200/year UPI cashback.',
        'deadline': futureIso,
        'documents_required': [
          'Aadhaar card linked to mobile number',
          'Voter ID card',
          'Vending certificate or Urban Local Body recommendation letter',
          'Bank passbook',
        ],
        'official_url': 'https://pmsvanidhi.mohua.gov.in',
        'source_domain': 'pmsvanidhi.mohua.gov.in',
        'last_verified': todayIso,
        'match_score': clampScore(svanidhiScore),
      },
      {
        'id': 'indira-gandhi-old-age-pension-6',
        'name': isHindi
            ? 'इंदिरा गांधी राष्ट्रीय वृद्धावस्था / सामाजिक पेंशन योजना'
            : 'Indira Gandhi National Old Age Pension Scheme (IGNOAPS)',
        'level': 'Central',
        'category': 'Pension',
        'summary': isHindi
            ? 'बीपीएल (BPL) परिवारों के वरिष्ठ नागरिकों व पात्र लाभार्थियों को मासिक पेंशन सहायता।'
            : 'Monthly pension support for senior citizens belonging to Below Poverty Line households to assist with basic living and healthcare expenses.',
        'why_you_qualify': [
          if (isWidowed)
            (isHindi
                ? 'विधवा पेंशन / सामाजिक सुरक्षा योजनाओं के लिए अपनी पात्रता भी जांचें'
                : 'Also check dedicated widow & social security pension options for widowed applicants')
          else if (isBpl)
            (isHindi
                ? 'BPL स्थिति पेंशन और सामाजिक सुरक्षा योजनाओं के लिए प्रासंगिक है'
                : 'BPL household status is relevant for social pension verification')
          else
            (isHindi
                ? 'वरिष्ठ नागरिकों के लिए नियमित मासिक सहायता'
                : 'Provides regular monthly financial support for eligible senior citizens'),
        ],
        'eligibility': [
          'Applicant must be aged 60 years or older',
          'Must belong to a household below the poverty line (BPL)',
        ],
        'benefits':
            'Monthly pension of Rs 200 to Rs 500 from Central Government plus matching state top-up (up to Rs 1,000-Rs 1,500/month depending on state).',
        'deadline': null,
        'documents_required': [
          'Aadhaar card',
          'Age proof (Voter ID / Birth certificate / School record)',
          'BPL card or income certificate',
          'Bank or Post Office account passbook',
        ],
        'official_url': 'https://nsap.nic.in',
        'source_domain': 'nsap.nic.in',
        'last_verified': todayIso,
        'match_score': clampScore(pensionScore),
      },
      {
        'id': 'community-skill-grant-7',
        'name': isHindi
            ? 'राष्ट्रीय युवा डिजिटल एवं व्यावसायिक कौशल वृत्तिका'
            : 'National Youth Digital & Vocational Upskilling Stipend',
        'level': 'Central',
        'category': 'Education',
        'summary': isHindi
            ? 'पार्टनर पोर्टल पर सूचीबद्ध अल्पकालिक डिजिटल साक्षरता और रोज़गार तैयारी प्रशिक्षण।'
            : 'Short-term digital literacy and job-readiness training program listed on a partner portal.',
        'why_you_qualify': [
          if (isHindi)
            'कौशल प्रमाणन और रोज़गार तैयारी चाहने वाले युवाओं के लिए'
          else
            'Open to young job seekers and students seeking skill certification',
        ],
        'eligibility': [
          'Indian resident aged 18 to 35 years',
          'Minimum Class 10 pass',
        ],
        'benefits':
            'Free 8-week online/hybrid training with placement support.',
        'deadline': futureIso,
        'documents_required': [
          'ID proof',
          'Class 10 marksheet',
        ],
        'official_url': 'https://example-skill-portal.org',
        'source_domain': 'example-skill-portal.org',
        'last_verified': todayIso,
        'match_score': clampScore(skillScore),
      },
    ],
    'disclaimer': isHindi
        ? 'जानकारी सीधे आधिकारिक वेबसाइटों से ली गई है। आवेदन करने से पहले आधिकारिक साइट पर पात्रता और अंतिम तिथि की पुष्टि अवश्य करें।'
        : 'Information is fetched live from official websites. Always confirm eligibility and deadlines on the official site before applying.',
  };

  return SearchResponse.fromJson(mockJson);
}