import 'prayer_times.dart';

/// دولة يختار منها القارئ مدينته، وبها طريقة الحساب الافتراضية.
enum AzkarCountry {
  egypt('مصر', CalcMethod.egyptian),
  saudi('السعودية', CalcMethod.ummAlQura),
  uae('الإمارات', CalcMethod.ummAlQura),
  kuwait('الكويت', CalcMethod.ummAlQura),
  qatar('قطر', CalcMethod.ummAlQura),
  bahrain('البحرين', CalcMethod.ummAlQura),
  oman('عُمان', CalcMethod.ummAlQura),
  jordan('الأردن', CalcMethod.muslimWorldLeague),
  palestine('فلسطين', CalcMethod.muslimWorldLeague),
  lebanon('لبنان', CalcMethod.muslimWorldLeague),
  syria('سوريا', CalcMethod.muslimWorldLeague),
  iraq('العراق', CalcMethod.muslimWorldLeague),
  yemen('اليمن', CalcMethod.muslimWorldLeague),
  sudan('السودان', CalcMethod.muslimWorldLeague),
  libya('ليبيا', CalcMethod.muslimWorldLeague),
  tunisia('تونس', CalcMethod.muslimWorldLeague),
  algeria('الجزائر', CalcMethod.muslimWorldLeague),
  morocco('المغرب', CalcMethod.muslimWorldLeague),
  mauritania('موريتانيا', CalcMethod.muslimWorldLeague),
  somalia('الصومال', CalcMethod.muslimWorldLeague),
  djibouti('جيبوتي', CalcMethod.muslimWorldLeague),
  comoros('جزر القمر', CalcMethod.muslimWorldLeague),

  const AzkarCountry(this.label, this.method);

  /// اسم الدولة بالعربية كما يظهر في قائمة المدن.
  final String label;

  /// طريقة الحساب المعتمدة لهذه الدولة.
  final CalcMethod method;
}

/// مدينة بمعالمها: اسمها العربي، إحداثياتها، ومنطقتها الزمنية.
class AzkarCity {
  const AzkarCity(
    this.id,
    this.name,
    this.country,
    this.latitude,
    this.longitude,
    this.timeZone,
  );

  /// معرّف ثابت يُحفظ على الجهاز.
  final String id;

  /// اسم المدينة كما يُقرأ في القائمة.
  final String name;

  final AzkarCountry country;
  final double latitude;
  final double longitude;

  /// اسم المنطقة الزمنية (IANA) التي تُحسب بها المواقيت وتُطلق بها التنبيهات.
  final String timeZone;

  CalcMethod get defaultMethod => country.method;

  /// الاسم مع الدولة، كما يظهر في صف الاختيار.
  String get fullLabel => '$name، ${country.label}';
}

/// كل المدن المتاحة: محافظات مصر ثم مدن الدول العربية.
const List<AzkarCity> allCities = <AzkarCity>[
  // مصر
  AzkarCity('eg_cairo', 'القاهرة', AzkarCountry.egypt, 30.0444, 31.2357, 'Africa/Cairo'),
  AzkarCity('eg_giza', 'الجيزة', AzkarCountry.egypt, 30.0131, 31.2089, 'Africa/Cairo'),
  AzkarCity('eg_alexandria', 'الإسكندرية', AzkarCountry.egypt, 31.2001, 29.9187, 'Africa/Cairo'),
  AzkarCity('eg_mansoura', 'المنصورة', AzkarCountry.egypt, 31.0409, 31.3785, 'Africa/Cairo'),
  AzkarCity('eg_zagazig', 'الزقازيق', AzkarCountry.egypt, 30.5877, 31.5020, 'Africa/Cairo'),
  AzkarCity('eg_banha', 'بنها', AzkarCountry.egypt, 30.4667, 31.1833, 'Africa/Cairo'),
  AzkarCity('eg_tanta', 'طنطا', AzkarCountry.egypt, 30.7865, 31.0004, 'Africa/Cairo'),
  AzkarCity('eg_shebin', 'شبين الكوم', AzkarCountry.egypt, 30.5543, 31.0090, 'Africa/Cairo'),
  AzkarCity('eg_damanhour', 'دمنهور', AzkarCountry.egypt, 31.0341, 30.4682, 'Africa/Cairo'),
  AzkarCity('eg_kafrelsheikh', 'كفر الشيخ', AzkarCountry.egypt, 31.1107, 30.9388, 'Africa/Cairo'),
  AzkarCity('eg_damietta', 'دمياط', AzkarCountry.egypt, 31.4165, 31.8133, 'Africa/Cairo'),
  AzkarCity('eg_portsaid', 'بورسعيد', AzkarCountry.egypt, 31.2653, 32.3019, 'Africa/Cairo'),
  AzkarCity('eg_ismailia', 'الإسماعيلية', AzkarCountry.egypt, 30.5965, 32.2715, 'Africa/Cairo'),
  AzkarCity('eg_suez', 'السويس', AzkarCountry.egypt, 29.9668, 32.5498, 'Africa/Cairo'),
  AzkarCity('eg_arish', 'العريش', AzkarCountry.egypt, 31.1316, 33.7984, 'Africa/Cairo'),
  AzkarCity('eg_tor', 'الطور', AzkarCountry.egypt, 28.2410, 33.6222, 'Africa/Cairo'),
  AzkarCity('eg_fayoum', 'الفيوم', AzkarCountry.egypt, 29.3084, 30.8428, 'Africa/Cairo'),
  AzkarCity('eg_benisuef', 'بني سويف', AzkarCountry.egypt, 29.0661, 31.0994, 'Africa/Cairo'),
  AzkarCity('eg_minya', 'المنيا', AzkarCountry.egypt, 28.1099, 30.7503, 'Africa/Cairo'),
  AzkarCity('eg_asyut', 'أسيوط', AzkarCountry.egypt, 27.1809, 31.1837, 'Africa/Cairo'),
  AzkarCity('eg_sohag', 'سوهاج', AzkarCountry.egypt, 26.5591, 31.6957, 'Africa/Cairo'),
  AzkarCity('eg_qena', 'قنا', AzkarCountry.egypt, 26.1551, 32.7160, 'Africa/Cairo'),
  AzkarCity('eg_luxor', 'الأقصر', AzkarCountry.egypt, 25.6872, 32.6396, 'Africa/Cairo'),
  AzkarCity('eg_aswan', 'أسوان', AzkarCountry.egypt, 24.0889, 32.8998, 'Africa/Cairo'),
  AzkarCity('eg_hurghada', 'الغردقة', AzkarCountry.egypt, 27.2579, 33.8116, 'Africa/Cairo'),
  AzkarCity('eg_kharga', 'الخارجة', AzkarCountry.egypt, 25.4510, 30.5464, 'Africa/Cairo'),
  AzkarCity('eg_matrouh', 'مرسى مطروح', AzkarCountry.egypt, 31.3543, 27.2373, 'Africa/Cairo'),
  // السعودية
  AzkarCity('sa_riyadh', 'الرياض', AzkarCountry.saudi, 24.7136, 46.6753, 'Asia/Riyadh'),
  AzkarCity('sa_makkah', 'مكة المكرمة', AzkarCountry.saudi, 21.4225, 39.8262, 'Asia/Riyadh'),
  AzkarCity('sa_madinah', 'المدينة المنورة', AzkarCountry.saudi, 24.5247, 39.5692, 'Asia/Riyadh'),
  AzkarCity('sa_jeddah', 'جدة', AzkarCountry.saudi, 21.4858, 39.1925, 'Asia/Riyadh'),
  AzkarCity('sa_dammam', 'الدمام', AzkarCountry.saudi, 26.4207, 50.0888, 'Asia/Riyadh'),
  AzkarCity('sa_taif', 'الطائف', AzkarCountry.saudi, 21.2703, 40.4158, 'Asia/Riyadh'),
  AzkarCity('sa_tabuk', 'تبوك', AzkarCountry.saudi, 28.3835, 36.5662, 'Asia/Riyadh'),
  AzkarCity('sa_buraydah', 'بريدة', AzkarCountry.saudi, 26.3260, 43.9750, 'Asia/Riyadh'),
  AzkarCity('sa_khamismushait', 'خميس مشيط', AzkarCountry.saudi, 18.3000, 42.7333, 'Asia/Riyadh'),
  AzkarCity('sa_abha', 'أبها', AzkarCountry.saudi, 18.2164, 42.5053, 'Asia/Riyadh'),
  AzkarCity('sa_hail', 'حائل', AzkarCountry.saudi, 27.5219, 41.6907, 'Asia/Riyadh'),
  AzkarCity('sa_najran', 'نجران', AzkarCountry.saudi, 17.4917, 44.1322, 'Asia/Riyadh'),
  AzkarCity('sa_jazan', 'جازان', AzkarCountry.saudi, 16.8892, 42.5511, 'Asia/Riyadh'),
  AzkarCity('sa_hofuf', 'الهفوف', AzkarCountry.saudi, 25.3647, 49.5873, 'Asia/Riyadh'),
  AzkarCity('sa_yanbu', 'ينبع', AzkarCountry.saudi, 24.0895, 38.0618, 'Asia/Riyadh'),
  AzkarCity('sa_jubail', 'الجبيل', AzkarCountry.saudi, 27.0046, 49.6461, 'Asia/Riyadh'),
  AzkarCity('sa_arar', 'عرعر', AzkarCountry.saudi, 30.9753, 41.0381, 'Asia/Riyadh'),
  AzkarCity('sa_sakaka', 'سكاكا', AzkarCountry.saudi, 29.9697, 40.2064, 'Asia/Riyadh'),
  // الإمارات
  AzkarCity('ae_abudhabi', 'أبوظبي', AzkarCountry.uae, 24.4539, 54.3773, 'Asia/Dubai'),
  AzkarCity('ae_dubai', 'دبي', AzkarCountry.uae, 25.2048, 55.2708, 'Asia/Dubai'),
  AzkarCity('ae_sharjah', 'الشارقة', AzkarCountry.uae, 25.3463, 55.4209, 'Asia/Dubai'),
  AzkarCity('ae_alain', 'العين', AzkarCountry.uae, 24.1302, 55.8023, 'Asia/Dubai'),
  AzkarCity('ae_ajman', 'عجمان', AzkarCountry.uae, 25.4052, 55.5136, 'Asia/Dubai'),
  AzkarCity('ae_rasalkhaimah', 'رأس الخيمة', AzkarCountry.uae, 25.7895, 55.9432, 'Asia/Dubai'),
  AzkarCity('ae_fujairah', 'الفجيرة', AzkarCountry.uae, 25.1288, 56.3265, 'Asia/Dubai'),
  AzkarCity('ae_ummalquwain', 'أم القيوين', AzkarCountry.uae, 25.5647, 55.5533, 'Asia/Dubai'),
  AzkarCity('ae_khorfakkan', 'خورفكان', AzkarCountry.uae, 25.3392, 56.3581, 'Asia/Dubai'),
  // الكويت
  AzkarCity('kw_kuwaitcity', 'مدينة الكويت', AzkarCountry.kuwait, 29.3759, 47.9774, 'Asia/Kuwait'),
  AzkarCity('kw_hawalli', 'حولي', AzkarCountry.kuwait, 29.3328, 48.0286, 'Asia/Kuwait'),
  AzkarCity('kw_farwaniya', 'الفروانية', AzkarCountry.kuwait, 29.2775, 47.9587, 'Asia/Kuwait'),
  AzkarCity('kw_ahmadi', 'الأحمدي', AzkarCountry.kuwait, 29.0769, 48.0838, 'Asia/Kuwait'),
  AzkarCity('kw_jahra', 'الجهراء', AzkarCountry.kuwait, 29.3375, 47.6581, 'Asia/Kuwait'),
  // قطر
  AzkarCity('qa_doha', 'الدوحة', AzkarCountry.qatar, 25.2854, 51.5310, 'Asia/Qatar'),
  AzkarCity('qa_rayyan', 'الريان', AzkarCountry.qatar, 25.2919, 51.4244, 'Asia/Qatar'),
  AzkarCity('qa_wakra', 'الوكرة', AzkarCountry.qatar, 25.1659, 51.5985, 'Asia/Qatar'),
  AzkarCity('qa_khor', 'الخور', AzkarCountry.qatar, 25.6839, 51.5058, 'Asia/Qatar'),
  AzkarCity('qa_ummsalal', 'أم صلال', AzkarCountry.qatar, 25.4697, 51.3975, 'Asia/Qatar'),
  AzkarCity('qa_shamal', 'الشمال', AzkarCountry.qatar, 26.1167, 51.2167, 'Asia/Qatar'),
  // البحرين
  AzkarCity('bh_manama', 'المنامة', AzkarCountry.bahrain, 26.2285, 50.5860, 'Asia/Bahrain'),
  AzkarCity('bh_muharraq', 'المحرق', AzkarCountry.bahrain, 26.2572, 50.6119, 'Asia/Bahrain'),
  AzkarCity('bh_rifa', 'الرفاع', AzkarCountry.bahrain, 26.1300, 50.5550, 'Asia/Bahrain'),
  AzkarCity('bh_hamad', 'مدينة حمد', AzkarCountry.bahrain, 26.1153, 50.5069, 'Asia/Bahrain'),
  AzkarCity('bh_isa', 'عيسى', AzkarCountry.bahrain, 26.1736, 50.5483, 'Asia/Bahrain'),
  // عُمان
  AzkarCity('om_muscat', 'مسقط', AzkarCountry.oman, 23.5880, 58.3829, 'Asia/Muscat'),
  AzkarCity('om_salalah', 'صلالة', AzkarCountry.oman, 17.0151, 54.0924, 'Asia/Muscat'),
  AzkarCity('om_sohar', 'صحار', AzkarCountry.oman, 24.3419, 56.7094, 'Asia/Muscat'),
  AzkarCity('om_nizwa', 'نزوى', AzkarCountry.oman, 22.9333, 57.5333, 'Asia/Muscat'),
  AzkarCity('om_sur', 'صور', AzkarCountry.oman, 22.5667, 59.5289, 'Asia/Muscat'),
  AzkarCity('om_buraimi', 'البريمي', AzkarCountry.oman, 24.2500, 55.7833, 'Asia/Muscat'),
  AzkarCity('om_ibri', 'عبري', AzkarCountry.oman, 23.2333, 56.5000, 'Asia/Muscat'),
  AzkarCity('om_rustaq', 'الرستاق', AzkarCountry.oman, 23.3908, 57.4244, 'Asia/Muscat'),
  AzkarCity('om_ibra', 'إبراء', AzkarCountry.oman, 22.6906, 58.5333, 'Asia/Muscat'),
  // الأردن
  AzkarCity('jo_amman', 'عمّان', AzkarCountry.jordan, 31.9539, 35.9106, 'Asia/Amman'),
  AzkarCity('jo_zarqa', 'الزرقاء', AzkarCountry.jordan, 32.0728, 36.0876, 'Asia/Amman'),
  AzkarCity('jo_irbid', 'إربد', AzkarCountry.jordan, 32.5556, 35.8500, 'Asia/Amman'),
  AzkarCity('jo_aqaba', 'العقبة', AzkarCountry.jordan, 29.5321, 35.0063, 'Asia/Amman'),
  AzkarCity('jo_salt', 'السلط', AzkarCountry.jordan, 32.0392, 35.7272, 'Asia/Amman'),
  AzkarCity('jo_mafraq', 'المفرق', AzkarCountry.jordan, 32.3406, 36.2081, 'Asia/Amman'),
  AzkarCity('jo_madaba', 'مادبا', AzkarCountry.jordan, 31.7159, 35.7938, 'Asia/Amman'),
  AzkarCity('jo_jerash', 'جرش', AzkarCountry.jordan, 32.2808, 35.8992, 'Asia/Amman'),
  AzkarCity('jo_maan', 'معان', AzkarCountry.jordan, 30.1962, 35.7341, 'Asia/Amman'),
  // فلسطين
  AzkarCity('ps_gaza', 'غزة', AzkarCountry.palestine, 31.5017, 34.4668, 'Asia/Gaza'),
  AzkarCity('ps_ramallah', 'رام الله', AzkarCountry.palestine, 31.9038, 35.2034, 'Asia/Hebron'),
  AzkarCity('ps_nablus', 'نابلس', AzkarCountry.palestine, 32.2211, 35.2544, 'Asia/Hebron'),
  AzkarCity('ps_hebron', 'الخليل', AzkarCountry.palestine, 31.5326, 35.0998, 'Asia/Hebron'),
  AzkarCity('ps_bethlehem', 'بيت لحم', AzkarCountry.palestine, 31.7054, 35.2024, 'Asia/Hebron'),
  AzkarCity('ps_jenin', 'جنين', AzkarCountry.palestine, 32.4615, 35.3008, 'Asia/Hebron'),
  AzkarCity('ps_tulkarm', 'طولكرم', AzkarCountry.palestine, 32.3104, 35.0286, 'Asia/Hebron'),
  AzkarCity('ps_jericho', 'أريحا', AzkarCountry.palestine, 31.8667, 35.4500, 'Asia/Hebron'),
  AzkarCity('ps_khanyounis', 'خان يونس', AzkarCountry.palestine, 31.3400, 34.3060, 'Asia/Gaza'),
  AzkarCity('ps_rafah', 'رفح', AzkarCountry.palestine, 31.2968, 34.2455, 'Asia/Gaza'),
  // لبنان
  AzkarCity('lb_beirut', 'بيروت', AzkarCountry.lebanon, 33.8938, 35.5018, 'Asia/Beirut'),
  AzkarCity('lb_tripolilb', 'طرابلس', AzkarCountry.lebanon, 34.4367, 35.8497, 'Asia/Beirut'),
  AzkarCity('lb_saida', 'صيدا', AzkarCountry.lebanon, 33.5571, 35.3729, 'Asia/Beirut'),
  AzkarCity('lb_tyre', 'صور', AzkarCountry.lebanon, 33.2705, 35.2038, 'Asia/Beirut'),
  AzkarCity('lb_zahle', 'زحلة', AzkarCountry.lebanon, 33.8463, 35.9019, 'Asia/Beirut'),
  AzkarCity('lb_jounieh', 'جونية', AzkarCountry.lebanon, 33.9808, 35.6178, 'Asia/Beirut'),
  AzkarCity('lb_baalbek', 'بعلبك', AzkarCountry.lebanon, 34.0058, 36.2181, 'Asia/Beirut'),
  AzkarCity('lb_nabatieh', 'النبطية', AzkarCountry.lebanon, 33.3789, 35.4839, 'Asia/Beirut'),
  // سوريا
  AzkarCity('sy_damascus', 'دمشق', AzkarCountry.syria, 33.5138, 36.2765, 'Asia/Damascus'),
  AzkarCity('sy_aleppo', 'حلب', AzkarCountry.syria, 36.2021, 37.1343, 'Asia/Damascus'),
  AzkarCity('sy_homs', 'حمص', AzkarCountry.syria, 34.7308, 36.7090, 'Asia/Damascus'),
  AzkarCity('sy_hama', 'حماة', AzkarCountry.syria, 35.1318, 36.7578, 'Asia/Damascus'),
  AzkarCity('sy_latakia', 'اللاذقية', AzkarCountry.syria, 35.5196, 35.7915, 'Asia/Damascus'),
  AzkarCity('sy_tartus', 'طرطوس', AzkarCountry.syria, 34.8890, 35.8866, 'Asia/Damascus'),
  AzkarCity('sy_deirezzor', 'دير الزور', AzkarCountry.syria, 35.3359, 40.1408, 'Asia/Damascus'),
  AzkarCity('sy_raqqa', 'الرقة', AzkarCountry.syria, 35.9594, 38.9981, 'Asia/Damascus'),
  AzkarCity('sy_hasakah', 'الحسكة', AzkarCountry.syria, 36.5024, 40.7477, 'Asia/Damascus'),
  AzkarCity('sy_idlib', 'إدلب', AzkarCountry.syria, 35.9306, 36.6339, 'Asia/Damascus'),
  AzkarCity('sy_suweida', 'السويداء', AzkarCountry.syria, 32.7094, 36.5694, 'Asia/Damascus'),
  AzkarCity('sy_daraa', 'درعا', AzkarCountry.syria, 32.6189, 36.1021, 'Asia/Damascus'),
  AzkarCity('sy_qamishli', 'القامشلي', AzkarCountry.syria, 37.0525, 41.2296, 'Asia/Damascus'),
  // العراق
  AzkarCity('iq_baghdad', 'بغداد', AzkarCountry.iraq, 33.3152, 44.3661, 'Asia/Baghdad'),
  AzkarCity('iq_basra', 'البصرة', AzkarCountry.iraq, 30.5085, 47.7804, 'Asia/Baghdad'),
  AzkarCity('iq_mosul', 'الموصل', AzkarCountry.iraq, 36.3350, 43.1189, 'Asia/Baghdad'),
  AzkarCity('iq_erbil', 'أربيل', AzkarCountry.iraq, 36.1911, 44.0092, 'Asia/Baghdad'),
  AzkarCity('iq_najaf', 'النجف', AzkarCountry.iraq, 31.9989, 44.3297, 'Asia/Baghdad'),
  AzkarCity('iq_karbala', 'كربلاء', AzkarCountry.iraq, 32.6160, 44.0249, 'Asia/Baghdad'),
  AzkarCity('iq_kirkuk', 'كركوك', AzkarCountry.iraq, 35.4681, 44.3922, 'Asia/Baghdad'),
  AzkarCity('iq_sulaymaniyah', 'السليمانية', AzkarCountry.iraq, 35.5613, 45.4358, 'Asia/Baghdad'),
  AzkarCity('iq_nasiriyah', 'الناصرية', AzkarCountry.iraq, 31.0439, 46.2575, 'Asia/Baghdad'),
  AzkarCity('iq_hilla', 'الحلة', AzkarCountry.iraq, 32.4833, 44.4333, 'Asia/Baghdad'),
  AzkarCity('iq_diwaniya', 'الديوانية', AzkarCountry.iraq, 31.9928, 44.9256, 'Asia/Baghdad'),
  AzkarCity('iq_kut', 'الكوت', AzkarCountry.iraq, 32.5128, 45.8181, 'Asia/Baghdad'),
  AzkarCity('iq_ramadi', 'الرمادي', AzkarCountry.iraq, 33.4258, 43.3000, 'Asia/Baghdad'),
  AzkarCity('iq_dohuk', 'دهوك', AzkarCountry.iraq, 36.8667, 42.9500, 'Asia/Baghdad'),
  AzkarCity('iq_samarra', 'سامراء', AzkarCountry.iraq, 34.1983, 43.8742, 'Asia/Baghdad'),
  AzkarCity('iq_tikrit', 'تكريت', AzkarCountry.iraq, 34.6100, 43.6786, 'Asia/Baghdad'),
  // اليمن
  AzkarCity('ye_sanaa', 'صنعاء', AzkarCountry.yemen, 15.3694, 44.1910, 'Asia/Aden'),
  AzkarCity('ye_aden', 'عدن', AzkarCountry.yemen, 12.7855, 45.0187, 'Asia/Aden'),
  AzkarCity('ye_taiz', 'تعز', AzkarCountry.yemen, 13.5795, 44.0209, 'Asia/Aden'),
  AzkarCity('ye_hodeidah', 'الحديدة', AzkarCountry.yemen, 14.7978, 42.9545, 'Asia/Aden'),
  AzkarCity('ye_ibb', 'إب', AzkarCountry.yemen, 13.9667, 44.1667, 'Asia/Aden'),
  AzkarCity('ye_mukalla', 'المكلا', AzkarCountry.yemen, 14.5411, 49.1242, 'Asia/Aden'),
  AzkarCity('ye_seiyun', 'سيئون', AzkarCountry.yemen, 15.9430, 48.7873, 'Asia/Aden'),
  AzkarCity('ye_dhamar', 'ذمار', AzkarCountry.yemen, 14.5428, 44.4053, 'Asia/Aden'),
  AzkarCity('ye_marib', 'مأرب', AzkarCountry.yemen, 15.4622, 45.3257, 'Asia/Aden'),
  // السودان
  AzkarCity('sd_khartoum', 'الخرطوم', AzkarCountry.sudan, 15.5007, 32.5599, 'Africa/Khartoum'),
  AzkarCity('sd_omdurman', 'أم درمان', AzkarCountry.sudan, 15.6445, 32.4777, 'Africa/Khartoum'),
  AzkarCity('sd_bahri', 'الخرطوم بحري', AzkarCountry.sudan, 15.6333, 32.5333, 'Africa/Khartoum'),
  AzkarCity('sd_portsudan', 'بورتسودان', AzkarCountry.sudan, 19.6158, 37.2164, 'Africa/Khartoum'),
  AzkarCity('sd_nyala', 'نيالا', AzkarCountry.sudan, 12.0500, 24.8833, 'Africa/Khartoum'),
  AzkarCity('sd_kassala', 'كسلا', AzkarCountry.sudan, 15.4500, 36.4000, 'Africa/Khartoum'),
  AzkarCity('sd_elobied', 'الأبيض', AzkarCountry.sudan, 13.1833, 30.2167, 'Africa/Khartoum'),
  AzkarCity('sd_wadmadani', 'ود مدني', AzkarCountry.sudan, 14.4000, 33.5167, 'Africa/Khartoum'),
  AzkarCity('sd_atbara', 'عطبرة', AzkarCountry.sudan, 17.7000, 33.9833, 'Africa/Khartoum'),
  AzkarCity('sd_elfasher', 'الفاشر', AzkarCountry.sudan, 13.6333, 25.3500, 'Africa/Khartoum'),
  // ليبيا
  AzkarCity('ly_tripoli', 'طرابلس', AzkarCountry.libya, 32.8872, 13.1913, 'Africa/Tripoli'),
  AzkarCity('ly_benghazi', 'بنغازي', AzkarCountry.libya, 32.1167, 20.0667, 'Africa/Tripoli'),
  AzkarCity('ly_misrata', 'مصراتة', AzkarCountry.libya, 32.3754, 15.0925, 'Africa/Tripoli'),
  AzkarCity('ly_zawiya', 'الزاوية', AzkarCountry.libya, 32.7571, 12.7276, 'Africa/Tripoli'),
  AzkarCity('ly_bayda', 'البيضاء', AzkarCountry.libya, 32.7628, 21.7550, 'Africa/Tripoli'),
  AzkarCity('ly_tobruk', 'طبرق', AzkarCountry.libya, 32.0836, 23.9536, 'Africa/Tripoli'),
  AzkarCity('ly_sabha', 'سبها', AzkarCountry.libya, 27.0377, 14.4283, 'Africa/Tripoli'),
  AzkarCity('ly_sirte', 'سرت', AzkarCountry.libya, 31.2086, 16.5887, 'Africa/Tripoli'),
  AzkarCity('ly_derna', 'درنة', AzkarCountry.libya, 32.7559, 22.6366, 'Africa/Tripoli'),
  AzkarCity('ly_khums', 'الخمس', AzkarCountry.libya, 32.6486, 14.2619, 'Africa/Tripoli'),
  // تونس
  AzkarCity('tn_tunis', 'تونس', AzkarCountry.tunisia, 36.8065, 10.1815, 'Africa/Tunis'),
  AzkarCity('tn_sfax', 'صفاقس', AzkarCountry.tunisia, 34.7406, 10.7603, 'Africa/Tunis'),
  AzkarCity('tn_sousse', 'سوسة', AzkarCountry.tunisia, 35.8256, 10.6084, 'Africa/Tunis'),
  AzkarCity('tn_kairouan', 'القيروان', AzkarCountry.tunisia, 35.6781, 10.0963, 'Africa/Tunis'),
  AzkarCity('tn_bizerte', 'بنزرت', AzkarCountry.tunisia, 37.2744, 9.8739, 'Africa/Tunis'),
  AzkarCity('tn_gabes', 'قابس', AzkarCountry.tunisia, 33.8815, 10.0982, 'Africa/Tunis'),
  AzkarCity('tn_ariana', 'أريانة', AzkarCountry.tunisia, 36.8665, 10.1647, 'Africa/Tunis'),
  AzkarCity('tn_monastir', 'المنستير', AzkarCountry.tunisia, 35.7770, 10.8262, 'Africa/Tunis'),
  AzkarCity('tn_nabeul', 'نابل', AzkarCountry.tunisia, 36.4513, 10.7357, 'Africa/Tunis'),
  AzkarCity('tn_tatouine', 'تطاوين', AzkarCountry.tunisia, 32.9297, 10.4518, 'Africa/Tunis'),
  AzkarCity('tn_djerba', 'جربة', AzkarCountry.tunisia, 33.8750, 10.8578, 'Africa/Tunis'),
  AzkarCity('tn_medenine', 'مدنين', AzkarCountry.tunisia, 33.3549, 10.5055, 'Africa/Tunis'),
  // الجزائر
  AzkarCity('dz_algiers', 'الجزائر', AzkarCountry.algeria, 36.7538, 3.0588, 'Africa/Algiers'),
  AzkarCity('dz_oran', 'وهران', AzkarCountry.algeria, 35.6971, -0.6308, 'Africa/Algiers'),
  AzkarCity('dz_constantine', 'قسنطينة', AzkarCountry.algeria, 36.3650, 6.6147, 'Africa/Algiers'),
  AzkarCity('dz_annaba', 'عنابة', AzkarCountry.algeria, 36.9000, 7.7667, 'Africa/Algiers'),
  AzkarCity('dz_batna', 'باتنة', AzkarCountry.algeria, 35.5559, 6.1741, 'Africa/Algiers'),
  AzkarCity('dz_bejaia', 'بجاية', AzkarCountry.algeria, 36.7515, 5.0567, 'Africa/Algiers'),
  AzkarCity('dz_setif', 'سطيف', AzkarCountry.algeria, 36.1898, 5.4108, 'Africa/Algiers'),
  AzkarCity('dz_tlemcen', 'تلمسان', AzkarCountry.algeria, 34.8828, -1.3167, 'Africa/Algiers'),
  AzkarCity('dz_biskra', 'بسكرة', AzkarCountry.algeria, 34.8500, 5.7333, 'Africa/Algiers'),
  AzkarCity('dz_tiaret', 'تيارت', AzkarCountry.algeria, 35.3711, 1.3170, 'Africa/Algiers'),
  AzkarCity('dz_blida', 'البليدة', AzkarCountry.algeria, 36.4700, 2.8300, 'Africa/Algiers'),
  AzkarCity('dz_ouargla', 'ورقلة', AzkarCountry.algeria, 31.9500, 5.3167, 'Africa/Algiers'),
  AzkarCity('dz_ghardaia', 'غرداية', AzkarCountry.algeria, 32.4833, 3.6667, 'Africa/Algiers'),
  AzkarCity('dz_tamanrasset', 'تمنراست', AzkarCountry.algeria, 22.7850, 5.5228, 'Africa/Algiers'),
  AzkarCity('dz_adrar', 'أدرار', AzkarCountry.algeria, 27.8743, -0.2939, 'Africa/Algiers'),
  // المغرب
  AzkarCity('ma_rabat', 'الرباط', AzkarCountry.morocco, 34.0209, -6.8416, 'Africa/Casablanca'),
  AzkarCity('ma_casablanca', 'الدار البيضاء', AzkarCountry.morocco, 33.5731, -7.5898, 'Africa/Casablanca'),
  AzkarCity('ma_marrakesh', 'مراكش', AzkarCountry.morocco, 31.6295, -7.9811, 'Africa/Casablanca'),
  AzkarCity('ma_fes', 'فاس', AzkarCountry.morocco, 34.0181, -5.0078, 'Africa/Casablanca'),
  AzkarCity('ma_tangier', 'طنجة', AzkarCountry.morocco, 35.7595, -5.8340, 'Africa/Casablanca'),
  AzkarCity('ma_agadir', 'أكادير', AzkarCountry.morocco, 30.4278, -9.5981, 'Africa/Casablanca'),
  AzkarCity('ma_meknes', 'مكناس', AzkarCountry.morocco, 33.8935, -5.5473, 'Africa/Casablanca'),
  AzkarCity('ma_oujda', 'وجدة', AzkarCountry.morocco, 34.6814, -1.9086, 'Africa/Casablanca'),
  AzkarCity('ma_kenitra', 'القنيطرة', AzkarCountry.morocco, 34.2610, -6.5802, 'Africa/Casablanca'),
  AzkarCity('ma_tetouan', 'تطوان', AzkarCountry.morocco, 35.5785, -5.3684, 'Africa/Casablanca'),
  AzkarCity('ma_sale', 'سلا', AzkarCountry.morocco, 34.0531, -6.7985, 'Africa/Casablanca'),
  AzkarCity('ma_safi', 'آسفي', AzkarCountry.morocco, 32.2994, -9.2372, 'Africa/Casablanca'),
  AzkarCity('ma_eljadida', 'الجديدة', AzkarCountry.morocco, 33.2316, -8.5007, 'Africa/Casablanca'),
  AzkarCity('ma_benimellal', 'بني ملال', AzkarCountry.morocco, 32.3373, -6.3498, 'Africa/Casablanca'),
  AzkarCity('ma_nador', 'الناظور', AzkarCountry.morocco, 35.1681, -2.9335, 'Africa/Casablanca'),
  AzkarCity('ma_laayoune', 'العيون', AzkarCountry.morocco, 27.1536, -13.2033, 'Africa/El_Aaiun'),
  AzkarCity('ma_dakhla', 'الداخلة', AzkarCountry.morocco, 23.6848, -15.9580, 'Africa/El_Aaiun'),
  AzkarCity('ma_essaouira', 'الصويرة', AzkarCountry.morocco, 31.5085, -9.7595, 'Africa/Casablanca'),
  AzkarCity('ma_khouribga', 'خريبكة', AzkarCountry.morocco, 32.8811, -6.9063, 'Africa/Casablanca'),
  AzkarCity('ma_ouarzazate', 'ورزازات', AzkarCountry.morocco, 30.9189, -6.8934, 'Africa/Casablanca'),
  // موريتانيا
  AzkarCity('mr_nouakchott', 'نواكشوط', AzkarCountry.mauritania, 18.0735, -15.9582, 'Africa/Nouakchott'),
  AzkarCity('mr_nouadhibou', 'نواذيبو', AzkarCountry.mauritania, 20.9425, -17.0366, 'Africa/Nouakchott'),
  AzkarCity('mr_kiffa', 'كيفة', AzkarCountry.mauritania, 16.6167, -11.4000, 'Africa/Nouakchott'),
  AzkarCity('mr_roso', 'روزو', AzkarCountry.mauritania, 16.1500, -13.5000, 'Africa/Nouakchott'),
  AzkarCity('mr_zouerat', 'زويرات', AzkarCountry.mauritania, 22.7333, -12.4667, 'Africa/Nouakchott'),
  AzkarCity('mr_atar', 'أطار', AzkarCountry.mauritania, 20.5167, -13.0500, 'Africa/Nouakchott'),
  AzkarCity('mr_selibaby', 'سيليبابي', AzkarCountry.mauritania, 15.1667, -12.1833, 'Africa/Nouakchott'),
  // الصومال
  AzkarCity('so_mogadishu', 'مقديشو', AzkarCountry.somalia, 2.0469, 45.3182, 'Africa/Mogadishu'),
  AzkarCity('so_hargeisa', 'هرجيسا', AzkarCountry.somalia, 9.5600, 44.0650, 'Africa/Mogadishu'),
  AzkarCity('so_bosaso', 'بوصاصو', AzkarCountry.somalia, 11.2842, 49.1816, 'Africa/Mogadishu'),
  AzkarCity('so_kismayo', 'كيسمايو', AzkarCountry.somalia, 0.3581, 42.5453, 'Africa/Mogadishu'),
  AzkarCity('so_berbera', 'بربرة', AzkarCountry.somalia, 10.4356, 45.0164, 'Africa/Mogadishu'),
  AzkarCity('so_baidoa', 'بيدوا', AzkarCountry.somalia, 3.1167, 43.6500, 'Africa/Mogadishu'),
  AzkarCity('so_garowe', 'غاروي', AzkarCountry.somalia, 8.4000, 48.4833, 'Africa/Mogadishu'),
  // جيبوتي
  AzkarCity('dj_djibouti', 'جيبوتي', AzkarCountry.djibouti, 11.5721, 43.1456, 'Africa/Djibouti'),
  AzkarCity('dj_alisabieh', 'علي صبيح', AzkarCountry.djibouti, 11.1550, 42.7125, 'Africa/Djibouti'),
  AzkarCity('dj_tadjoura', 'تاجورة', AzkarCountry.djibouti, 11.7833, 42.8833, 'Africa/Djibouti'),
  AzkarCity('dj_dikhil', 'دخيل', AzkarCountry.djibouti, 11.1000, 42.3667, 'Africa/Djibouti'),
  AzkarCity('dj_obock', 'أوبوك', AzkarCountry.djibouti, 11.9667, 43.2833, 'Africa/Djibouti'),
  // جزر القمر
  AzkarCity('km_moroni', 'موروني', AzkarCountry.comoros, 11.7172, 43.2473, 'Indian/Comoro'),
  AzkarCity('km_mutsamudu', 'موتسامودو', AzkarCountry.comoros, 12.1667, 44.4000, 'Indian/Comoro'),
  AzkarCity('km_fomboni', 'فومبوني', AzkarCountry.comoros, 12.2833, 43.7333, 'Indian/Comoro'),
  AzkarCity('km_domoni', 'دوموني', AzkarCountry.comoros, 12.4667, 43.2833, 'Indian/Comoro'),
];

/// المدينة الافتراضية عند أول تشغيل.
const AzkarCity defaultCity = AzkarCity(
  'eg_suez',
  'السويس',
  AzkarCountry.egypt,
  29.9668,
  32.5498,
  'Africa/Cairo',
);

/// يرجع المدينة بمعرّفها، أو السويس إن لم يوجد.
AzkarCity cityById(String? id) {
  if (id != null) {
    for (final AzkarCity city in allCities) {
      if (city.id == id) {
        return city;
      }
    }
  }
  return defaultCity;
}

/// مدن دولة واحدة بترتيب القائمة.
List<AzkarCity> citiesOf(AzkarCountry country) =>
    <AzkarCity>[for (final AzkarCity c in allCities) if (c.country == country) c];

/// يوحّد الهمزات والتاء المربوطة والألف المقصورة ويحذف التشكيل،
/// حتى يجد البحث "الاسكندريه" و"الإسكندرية".
String normalizeArabic(String text) {
  final StringBuffer out = StringBuffer();
  for (final int code in text.trim().codeUnits) {
    if (code >= 0x064B && code <= 0x0652) {
      continue; // تشكيل
    }
    int c = code;
    if (c == 0x0623 || c == 0x0625 || c == 0x0622 || c == 0x0671) {
      c = 0x0627; // أ إ آ ٱ -> ا
    } else if (c == 0x0629) {
      c = 0x0647; // ة -> ه
    } else if (c == 0x0649) {
      c = 0x064A; // ى -> ي
    } else if (c == 0x0640) {
      continue; // تطويل
    }
    out.writeCharCode(c);
  }
  return out.toString().toLowerCase();
}

/// هل تطابق المدينة نص البحث؟ يطابق الاسم العربي واسم الدولة.
bool cityMatches(AzkarCity city, String query) {
  final String q = normalizeArabic(query);
  if (q.isEmpty) {
    return true;
  }
  return normalizeArabic(city.name).contains(q) ||
      normalizeArabic(city.country.label).contains(q);
}
