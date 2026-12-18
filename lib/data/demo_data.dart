// Demo content for the WAYFA prototype.
// Prices, availability and schedules are illustrative only — they are NOT
// live fares or real-time reservations.

import '../core/localization/l10n.dart';
import '../models/models.dart';

const img = _Img();

class _Img {
  const _Img();
  String get splash => 'assets/images/splash_santorini.jpg';
  String get onbMaldives => 'assets/images/onboarding_maldives.jpg';
  String get onbGroup => 'assets/images/onboarding_group.jpg';
  String get onbSolo => 'assets/images/onboarding_solo.jpg';
  String get santorini => 'assets/images/santorini.jpg';
  String get maldives => 'assets/images/maldives.jpg';
  String get paris => 'assets/images/paris.jpg';
  String get tokyo => 'assets/images/tokyo.jpg';
  String get swiss => 'assets/images/swiss_alps.jpg';
  String get dubai => 'assets/images/dubai.jpg';
  String get blossom => 'assets/images/japan_blossom.jpg';
  String get avatar => 'assets/images/avatar_aigerim.jpg';
  String get worldMap => 'assets/images/world_map.png';
  String get routeAegean => 'assets/images/route_aegean.png';
  String get logo => 'assets/logos/wayfa_logo.png';
}

// ---------------------------------------------------------------------------
// Categories
// ---------------------------------------------------------------------------
const kCategories = ['beach', 'mountains', 'adventure', 'luxury', 'culture'];

// ---------------------------------------------------------------------------
// Destinations
// ---------------------------------------------------------------------------
const kDestinations = <Destination>[
  Destination(
    id: 'santorini',
    name: LText('Santorini', 'Санторини', 'Санторини'),
    country: LText('Greece', 'Греция', 'Грекия'),
    tagline: LText('Whitewashed coast', 'Белоснежное побережье', 'Аппақ жағалау'),
    description: LText(
        'Cliff-top villages, volcanic beaches and long sunsets over the caldera. Good for slow mornings and coastal walks.',
        'Деревни на скалах, вулканические пляжи и долгие закаты над кальдерой. Идеально для неспешных утр и прогулок вдоль побережья.',
        'Жартас басындағы ауылдар, жанартау жағажайлары және кальдера үстіндегі ұзақ күн батуы. Асықпайтын таң мен жағалаудағы серуенге таптырмас орын.'),
    type: LText('Coast', 'Побережье', 'Жағалау'),
    image: 'assets/images/santorini.jpg',
    gallery: ['assets/images/splash_santorini.jpg', 'assets/images/hotel_pool.jpg', 'assets/images/hotel_breakfast.jpg'],
    categories: ['beach', 'luxury'],
    rating: 4.9,
    priceFrom: 1290,
    mapX: 0.576,
    mapY: 0.325,
  ),
  Destination(
    id: 'maldives',
    name: LText('Maldives', 'Мальдивы', 'Мальдив аралдары'),
    country: LText('Indian Ocean', 'Индийский океан', 'Үнді мұхиты'),
    tagline: LText('Overwater stays and quiet lagoons', 'Виллы над водой и тихие лагуны', 'Су үстіндегі виллалар мен тыныш лагуналар'),
    description: LText(
        'Turquoise lagoons, house reefs and villas set right above the water. The island issue of our 2027 collection.',
        'Бирюзовые лагуны, коралловые рифы и виллы прямо над водой. Островной выпуск нашей коллекции 2027.',
        'Көгілдір лагуналар, маржан рифтері және тура су үстіндегі виллалар. 2027 топтамамыздың аралдар туралы шығарылымы.'),
    type: LText('Beach', 'Пляж', 'Жағажай'),
    image: 'assets/images/maldives.jpg',
    gallery: ['assets/images/onboarding_maldives.jpg', 'assets/images/maldives.jpg'],
    categories: ['beach', 'luxury'],
    rating: 4.9,
    priceFrom: 2890,
    mapX: 0.719,
    mapY: 0.514,
  ),
  Destination(
    id: 'paris',
    name: LText('Paris', 'Париж', 'Париж'),
    country: LText('France', 'Франция', 'Франция'),
    tagline: LText('Art and food', 'Искусство и гастрономия', 'Өнер және ас'),
    description: LText(
        'Late-afternoon light on the Left Bank, small galleries, long lunches and evening walks along the Seine.',
        'Мягкий вечерний свет на Левом берегу, маленькие галереи, долгие обеды и прогулки вдоль Сены.',
        'Сол жағалаудағы кешкі жұмсақ жарық, шағын галереялар, ұзақ түскі ас және Сена бойындағы кешкі серуен.'),
    type: LText('Culture', 'Культура', 'Мәдениет'),
    image: 'assets/images/paris.jpg',
    gallery: ['assets/images/hotel_left_bank.jpg', 'assets/images/paris.jpg'],
    categories: ['culture', 'luxury'],
    rating: 4.8,
    priceFrom: 1180,
    mapX: 0.516,
    mapY: 0.228,
  ),
  Destination(
    id: 'tokyo',
    name: LText('Tokyo', 'Токио', 'Токио'),
    country: LText('Japan', 'Япония', 'Жапония'),
    tagline: LText('City at blue hour', 'Город в синий час', 'Көгілдір сағаттағы қала'),
    description: LText(
        'Lantern-lit side streets, quiet shrines and some of the best food in the world — Tokyo rewards curiosity.',
        'Улочки с фонарями, тихие святилища и одна из лучших кухонь мира — Токио щедро награждает любопытных.',
        'Шамдар жанған тар көшелер, тыныш ғибадатханалар және әлемдегі ең дәмді тағамдар — Токио қызығушылықты әрқашан бағалайды.'),
    type: LText('Culture', 'Культура', 'Мәдениет'),
    image: 'assets/images/tokyo.jpg',
    gallery: ['assets/images/japan_blossom.jpg', 'assets/images/tokyo.jpg'],
    categories: ['culture', 'adventure'],
    rating: 4.9,
    priceFrom: 2190,
    mapX: 0.900,
    mapY: 0.338,
  ),
  Destination(
    id: 'swiss',
    name: LText('Swiss Alps', 'Швейцарские Альпы', 'Швейцария Альпілері'),
    country: LText('Switzerland', 'Швейцария', 'Швейцария'),
    tagline: LText('Alpine scale', 'Альпийский размах', 'Альпі ауқымы'),
    description: LText(
        'Panoramic rail lines, glacier views and wildflower meadows. Summer is made for slow travel by train.',
        'Панорамные железные дороги, виды на ледники и цветущие луга. Лето создано для неспешных поездок на поезде.',
        'Панорамалық теміржолдар, мұздық көріністері және гүлді шалғындар. Жаз — пойызбен асықпай саяхаттау маусымы.'),
    type: LText('Mountains', 'Горы', 'Таулар'),
    image: 'assets/images/swiss_alps.jpg',
    gallery: ['assets/images/swiss_alps.jpg'],
    categories: ['mountains', 'adventure'],
    rating: 4.8,
    priceFrom: 2480,
  ),
  Destination(
    id: 'dubai',
    name: LText('Dubai', 'Дубай', 'Дубай'),
    country: LText('United Arab Emirates', 'Объединённые Арабские Эмираты', 'Біріккен Араб Әмірліктері'),
    tagline: LText('Desert skyline', 'Небоскрёбы в пустыне', 'Шөлдегі зәулім үйлер'),
    description: LText(
        'Sunset over the skyline, desert dunes at dawn and beach clubs on the Gulf — a short flight from Almaty.',
        'Закат над небоскрёбами, дюны на рассвете и пляжные клубы у залива — короткий перелёт из Алматы.',
        'Зәулім үйлер үстіндегі күн батуы, таң атқандағы шөл төбелері және шығанақ жағасындағы жағажай клубтары — Алматыдан қысқа ұшу.'),
    type: LText('Luxury', 'Люкс', 'Люкс'),
    image: 'assets/images/dubai.jpg',
    gallery: ['assets/images/hotel_dubai.jpg', 'assets/images/dubai.jpg'],
    categories: ['luxury', 'adventure'],
    rating: 4.7,
    priceFrom: 1490,
  ),
];

Destination destinationById(String id) =>
    kDestinations.firstWhere((d) => d.id == id, orElse: () => kDestinations.first);

// ---------------------------------------------------------------------------
// Guides & shared review copy
// ---------------------------------------------------------------------------
const _guideRole = LText('Local guide', 'Местный гид', 'Жергілікті гид');
const kGuideYuki = Guide('Yuki Tanaka', 'assets/images/guide_yuki.jpg', _guideRole);
const kGuideAnna = Guide('Anna Keller', 'assets/images/guide_anna.jpg', _guideRole);
const kGuideNikos = Guide('Nikos Pappas', 'assets/images/guide_nikos.jpg', _guideRole);

const kTourFaq = <Faq>[
  Faq(
    LText('What is included in the price?', 'Что входит в стоимость?', 'Бағаға не кіреді?'),
    LText(
        'Accommodation, daily breakfast, a local guide, internal transport and the activities listed in the itinerary. International flights are optional.',
        'Проживание, ежедневные завтраки, местный гид, внутренние переезды и активности из программы. Международные перелёты — по желанию.',
        'Тұру, күнделікті таңғы ас, жергілікті гид, ішкі көлік және бағдарламадағы іс-шаралар. Халықаралық ұшу — қалауыңыз бойынша.'),
  ),
  Faq(
    LText('Can I join as a solo traveler?', 'Можно ли поехать одному?', 'Жалғыз баруға бола ма?'),
    LText(
        'Yes. Around half of our guests travel solo, and Travel Buddy can match you with a roommate to avoid the single supplement.',
        'Да. Около половины наших гостей путешествуют в одиночку, а Travel Buddy поможет найти соседа по номеру без доплаты за одноместное размещение.',
        'Иә. Қонақтарымыздың жартысына жуығы жалғыз саяхаттайды, ал Travel Buddy бір орындық үстемеақысыз бөлмелес табуға көмектеседі.'),
  ),
  Faq(
    LText('What is the cancellation policy?', 'Каковы условия отмены?', 'Брондан бас тарту шарттары қандай?'),
    LText(
        'This is a demo app, so no real bookings are made. In a live version, cancellation terms would be shown before payment.',
        'Это демо-приложение — реальные бронирования не создаются. В рабочей версии условия отмены отображались бы до оплаты.',
        'Бұл демо-қосымша — нақты брондау жасалмайды. Жұмыс нұсқасында бас тарту шарттары төлемге дейін көрсетілер еді.'),
  ),
];

// ---------------------------------------------------------------------------
// Group tours
// ---------------------------------------------------------------------------
final kTours = <Tour>[
  Tour(
    id: 'japan',
    destinationId: 'tokyo',
    title: const LText('Japan Cherry Blossom', 'Цветение сакуры в Японии', 'Жапониядағы сакура гүлдеуі'),
    region: const LText('JAPAN · SPRING', 'ЯПОНИЯ · ВЕСНА', 'ЖАПОНИЯ · КӨКТЕМ'),
    season: const LText('SPRING 2027', 'ВЕСНА 2027', 'КӨКТЕМ 2027'),
    route: const LText('Tokyo → Kyoto → Osaka', 'Токио → Киото → Осака', 'Токио → Киото → Осака'),
    image: 'assets/images/japan_blossom.jpg',
    gallery: const ['assets/images/japan_blossom.jpg', 'assets/images/tokyo.jpg', 'assets/images/guide_yuki.jpg'],
    start: DateTime(2027, 3, 27),
    end: DateTime(2027, 4, 5),
    seatsLeft: 4,
    maxGroup: 12,
    price: 2690,
    rating: 4.9,
    reviewCount: 32,
    description: const LText(
        'Follow the cherry blossoms from Tokyo’s riverside paths to Kyoto’s temple gardens. With a local guide and a small group, you’ll take the shinkansen, spend a night in a ryokan and finish in Osaka’s lively food alleys.',
        'Следуйте за цветением сакуры — от набережных Токио до храмовых садов Киото. С местным гидом и небольшой группой вы прокатитесь на синкансэне, проведёте ночь в рёкане и завершите путешествие в оживлённых гастрономических переулках Осаки.',
        'Сакура гүлдеуінің соңынан еріңіз — Токионың өзен жағалауынан Киотоның ғибадатхана бақтарына дейін. Жергілікті гид пен шағын топпен синкансенге мініп, рёканда түнеп, саяхатты Осаканың қызу тағам көшелерінде аяқтайсыз.'),
    highlights: const [
      LText('Hanami picnic under the cherry blossoms', 'Пикник ханами под цветущей сакурой', 'Гүлдеген сакура астындағы ханами пикнигі'),
      LText('A night in a traditional ryokan', 'Ночь в традиционном рёкане', 'Дәстүрлі рёканда бір түн'),
      LText('Shinkansen ride from Tokyo to Kyoto', 'Поездка на синкансэне из Токио в Киото', 'Токиодан Киотоға синкансенмен сапар'),
      LText('Street-food evening in Osaka', 'Вечер уличной еды в Осаке', 'Осакадағы көше тағамдары кеші'),
    ],
    itinerary: const [
      ItineraryDay(LText('Arrive in Tokyo', 'Прибытие в Токио', 'Токиоға келу'),
          LText('Airport transfer and hotel check-in', 'Трансфер из аэропорта и заселение', 'Әуежайдан трансфер және қонақүйге орналасу')),
      ItineraryDay(LText('Tokyo in bloom', 'Токио в цвету', 'Гүлдеген Токио'),
          LText('Ueno Park and Asakusa', 'Парк Уэно и Асакуса', 'Уэно саябағы және Асакуса')),
      ItineraryDay(LText('Mount Fuji views', 'Виды на Фудзи', 'Фудзи тауының көрінісі'),
          LText('Day trip to Lake Kawaguchi', 'Поездка к озеру Кавагути', 'Кавагути көліне бір күндік сапар')),
      ItineraryDay(LText('Shinkansen to Kyoto', 'Синкансэн в Киото', 'Киотоға синкансенмен'),
          LText('Gion district at dusk', 'Квартал Гион в сумерках', 'Ымыртта Гион ауданы')),
      ItineraryDay(LText('Kyoto temple gardens', 'Храмовые сады Киото', 'Киото ғибадатхана бақтары'),
          LText('Philosopher’s Path and hanami picnic', 'Тропа философа и пикник ханами', 'Философ соқпағы және ханами пикнигі')),
      ItineraryDay(LText('Ryokan night', 'Ночь в рёкане', 'Рёкандағы түн'),
          LText('Hot springs and kaiseki dinner', 'Горячие источники и ужин кайсэки', 'Ыстық бұлақтар және кайсэки кешкі асы')),
      ItineraryDay(LText('Nara day trip', 'Поездка в Нару', 'Нараға сапар'),
          LText('Todai-ji temple and deer park', 'Храм Тодай-дзи и олений парк', 'Тодай-дзи ғибадатханасы және бұғы саябағы')),
      ItineraryDay(LText('Osaka food alleys', 'Гастрономическая Осака', 'Осаканың тағам көшелері'),
          LText('Dotonbori and Kuromon market', 'Дотонбори и рынок Куромон', 'Дотонбори және Куромон базары')),
      ItineraryDay(LText('Free day in Osaka', 'Свободный день в Осаке', 'Осакадағы бос күн'),
          LText('Optional castle visit', 'Замок Осаки по желанию', 'Қалауыңыз бойынша қамалға бару')),
      ItineraryDay(LText('Departure', 'Отъезд', 'Қайту'),
          LText('Transfer to Kansai Airport', 'Трансфер в аэропорт Кансай', 'Кансай әуежайына трансфер')),
    ],
    accommodation: const LText(
        '4-star hotels in Tokyo and Osaka, plus one night in a traditional ryokan near Kyoto. Twin or private rooms.',
        'Отели 4* в Токио и Осаке и одна ночь в традиционном рёкане под Киото. Двухместные или одноместные номера.',
        'Токио мен Осакадағы 4* қонақүйлер және Киото маңындағы дәстүрлі рёканда бір түн. Екі орындық немесе жеке бөлмелер.'),
    reviews: const [
      Review('Dana K.', 5, LText('Perfectly timed for the blossoms. Yuki made every day feel special.', 'Идеально попали в цветение. Юки сделала каждый день особенным.', 'Гүлдеу кезеңіне дәл түстік. Юки әр күнді ерекше етті.'),
          LText('Travelled in April 2026', 'Поездка в апреле 2026', '2026 жылдың сәуірінде барды')),
      Review('Marat S.', 5, LText('Small group, great hotels, and the ryokan night was the highlight.', 'Небольшая группа, отличные отели, а ночь в рёкане — главный момент.', 'Шағын топ, тамаша қонақүйлер, ал рёкандағы түн ең әсерлісі болды.'),
          LText('Travelled in March 2026', 'Поездка в марте 2026', '2026 жылдың наурызында барды')),
    ],
    guide: kGuideYuki,
  ),
  Tour(
    id: 'swiss',
    destinationId: 'swiss',
    title: const LText('Swiss Alps by rail', 'Швейцарские Альпы на поезде', 'Швейцария Альпілері пойызбен'),
    region: const LText('SWITZERLAND · SUMMER', 'ШВЕЙЦАРИЯ · ЛЕТО', 'ШВЕЙЦАРИЯ · ЖАЗ'),
    season: const LText('SUMMER 2027', 'ЛЕТО 2027', 'ЖАЗ 2027'),
    route: const LText('Zurich → Lucerne → Zermatt', 'Цюрих → Люцерн → Церматт', 'Цюрих → Люцерн → Церматт'),
    image: 'assets/images/swiss_alps.jpg',
    gallery: const ['assets/images/swiss_alps.jpg', 'assets/images/guide_anna.jpg'],
    start: DateTime(2027, 6, 12),
    end: DateTime(2027, 6, 19),
    seatsLeft: 6,
    maxGroup: 14,
    price: 2480,
    rating: 4.8,
    reviewCount: 41,
    description: const LText(
        'Ride Switzerland’s great panoramic railways, from Lake Lucerne to the foot of the Matterhorn. Mornings on mountain trails, afternoons on the train, evenings in cosy alpine hotels.',
        'Прокатитесь по знаменитым панорамным железным дорогам Швейцарии — от Люцернского озера до подножия Маттерхорна. Утром горные тропы, днём поезд, вечером уютные альпийские отели.',
        'Швейцарияның әйгілі панорамалық теміржолдарымен Люцерн көлінен Маттерхорн етегіне дейін саяхаттаңыз. Таңертең тау соқпақтары, күндіз пойыз, кешке жайлы альпі қонақүйлері.'),
    highlights: const [
      LText('Glacier Express panoramic carriage', 'Панорамный вагон Glacier Express', 'Glacier Express панорамалық вагоны'),
      LText('Sunrise over the Matterhorn', 'Рассвет над Маттерхорном', 'Маттерхорн үстіндегі таң'),
      LText('Boat cruise on Lake Lucerne', 'Прогулка на теплоходе по Люцернскому озеру', 'Люцерн көлінде кемемен серуен'),
    ],
    itinerary: const [
      ItineraryDay(LText('Arrive in Zurich', 'Прибытие в Цюрих', 'Цюрихке келу'),
          LText('Old town walk and welcome dinner', 'Прогулка по старому городу и ужин', 'Ескі қаламен серуен және кешкі ас')),
      ItineraryDay(LText('Lake Lucerne', 'Люцернское озеро', 'Люцерн көлі'),
          LText('Boat cruise and Chapel Bridge', 'Теплоход и Капелльбрюкке', 'Кемемен серуен және Капелль көпірі')),
      ItineraryDay(LText('Mount Pilatus', 'Гора Пилатус', 'Пилатус тауы'),
          LText('The world’s steepest cogwheel railway', 'Самая крутая зубчатая дорога в мире', 'Әлемдегі ең тік тісті теміржол')),
      ItineraryDay(LText('Glacier Express', 'Glacier Express', 'Glacier Express'),
          LText('Panoramic ride to Zermatt', 'Панорамная поездка в Церматт', 'Церматқа панорамалық сапар')),
      ItineraryDay(LText('Matterhorn morning', 'Утро у Маттерхорна', 'Маттерхорндағы таң'),
          LText('Gornergrat railway at sunrise', 'Горнерграт на рассвете', 'Таң атқанда Горнерграт теміржолы')),
      ItineraryDay(LText('Alpine trails', 'Альпийские тропы', 'Альпі соқпақтары'),
          LText('Five Lakes walk', 'Маршрут «Пять озёр»', '«Бес көл» маршруты')),
      ItineraryDay(LText('Bernese Oberland', 'Бернское нагорье', 'Берн таулы өлкесі'),
          LText('Interlaken and Lauterbrunnen valley', 'Интерлакен и долина Лаутербруннен', 'Интерлакен және Лаутербруннен аңғары')),
      ItineraryDay(LText('Departure', 'Отъезд', 'Қайту'),
          LText('Train to Zurich Airport', 'Поезд в аэропорт Цюриха', 'Цюрих әуежайына пойыз')),
    ],
    accommodation: const LText(
        'Family-run alpine hotels with mountain views, breakfast included every day.',
        'Семейные альпийские отели с видом на горы, завтрак включён каждый день.',
        'Тауға қарайтын отбасылық альпі қонақүйлері, күн сайын таңғы ас кіреді.'),
    reviews: const [
      Review('Laura M.', 5, LText('Every train ride was a postcard. Anna knew every trail.', 'Каждая поездка — как открытка. Анна знала каждую тропу.', 'Әр сапар ашықхаттай әдемі. Анна әр соқпақты білді.'),
          LText('Travelled in June 2026', 'Поездка в июне 2026', '2026 жылдың маусымында барды')),
    ],
    guide: kGuideAnna,
  ),
  Tour(
    id: 'greek',
    destinationId: 'santorini',
    title: const LText('Greek Islands Escape', 'Греческие острова', 'Грек аралдарына саяхат'),
    region: const LText('GREECE · AUTUMN', 'ГРЕЦИЯ · ОСЕНЬ', 'ГРЕКИЯ · КҮЗ'),
    season: const LText('AUTUMN 2027', 'ОСЕНЬ 2027', 'КҮЗ 2027'),
    route: const LText('Athens → Mykonos → Santorini', 'Афины → Миконос → Санторини', 'Афины → Миконос → Санторини'),
    image: 'assets/images/santorini.jpg',
    gallery: const ['assets/images/santorini.jpg', 'assets/images/splash_santorini.jpg', 'assets/images/guide_nikos.jpg'],
    start: DateTime(2027, 9, 4),
    end: DateTime(2027, 9, 11),
    seatsLeft: 8,
    maxGroup: 12,
    price: 2150,
    rating: 4.9,
    reviewCount: 27,
    description: const LText(
        'Island-hop the Cyclades by ferry with a small group: the Acropolis at golden hour, Mykonos windmills and three nights above the Santorini caldera.',
        'Путешествие по Кикладам на пароме с небольшой группой: Акрополь в золотой час, мельницы Миконоса и три ночи над кальдерой Санторини.',
        'Шағын топпен паром арқылы Киклад аралдарын аралау: алтын сағаттағы Акрополь, Миконос диірмендері және Санторини кальдерасы үстінде үш түн.'),
    highlights: const [
      LText('Acropolis at golden hour', 'Акрополь в золотой час', 'Алтын сағаттағы Акрополь'),
      LText('Sunset sail around the caldera', 'Закатная прогулка под парусом вокруг кальдеры', 'Кальдера айналасында күн батқандағы желкенді серуен'),
      LText('Cooking class with a local family', 'Кулинарный мастер-класс у местной семьи', 'Жергілікті отбасымен аспаздық сабақ'),
    ],
    itinerary: const [
      ItineraryDay(LText('Arrive in Athens', 'Прибытие в Афины', 'Афиныға келу'),
          LText('Plaka walk and rooftop dinner', 'Прогулка по Плаке и ужин на крыше', 'Плакамен серуен және шатырдағы кешкі ас')),
      ItineraryDay(LText('Ancient Athens', 'Древние Афины', 'Ежелгі Афины'),
          LText('Acropolis and museum', 'Акрополь и музей', 'Акрополь және мұражай')),
      ItineraryDay(LText('Ferry to Mykonos', 'Паром на Миконос', 'Миконосқа паром'),
          LText('Little Venice at sunset', 'Маленькая Венеция на закате', 'Күн батқандағы Кіші Венеция')),
      ItineraryDay(LText('Island beaches', 'Пляжи острова', 'Арал жағажайлары'),
          LText('Free day by the sea', 'Свободный день у моря', 'Теңіз жағасындағы бос күн')),
      ItineraryDay(LText('Arrive in Oia', 'Прибытие в Ию', 'Ияға келу'),
          LText('Check in and catch the sunset', 'Заселение и закат', 'Орналасу және күн батуын тамашалау')),
      ItineraryDay(LText('Caldera sail', 'Парусная прогулка', 'Кальдерада желкенді серуен'),
          LText('Hot springs and swimming', 'Горячие источники и купание', 'Ыстық бұлақтар және шомылу')),
      ItineraryDay(LText('Villages and wine', 'Деревни и вино', 'Ауылдар мен шарап'),
          LText('Pyrgos and a cooking class', 'Пиргос и кулинарный мастер-класс', 'Пиргос және аспаздық сабақ')),
      ItineraryDay(LText('Departure', 'Отъезд', 'Қайту'),
          LText('Transfer to the airport', 'Трансфер в аэропорт', 'Әуежайға трансфер')),
    ],
    accommodation: const LText(
        'Boutique hotels in Athens and Mykonos and cave suites in Oia with caldera views.',
        'Бутик-отели в Афинах и на Миконосе и пещерные сьюты в Ие с видом на кальдеру.',
        'Афины мен Миконостағы бутик-қонақүйлер және Ияда кальдераға қарайтын үңгір сьюттар.'),
    reviews: const [
      Review('Aliya T.', 5, LText('Nikos made us feel like locals. The sunset sail was unforgettable.', 'С Никосом мы почувствовали себя местными. Закатная прогулка незабываема.', 'Никос бізді жергілікті тұрғындардай сезіндірді. Күн батқандағы серуен ұмытылмас.'),
          LText('Travelled in September 2026', 'Поездка в сентябре 2026', '2026 жылдың қыркүйегінде барды')),
    ],
    guide: kGuideNikos,
  ),
];

Tour tourById(String id) => kTours.firstWhere((t) => t.id == id, orElse: () => kTours.first);

// ---------------------------------------------------------------------------
// Cruises
// ---------------------------------------------------------------------------
List<Cabin> _cabins(int base) => [
      Cabin(const LText('Interior', 'Внутренняя', 'Ішкі каюта'), const LText('Cosy and quiet', 'Уютно и тихо', 'Жайлы әрі тыныш'), base),
      Cabin(const LText('Ocean View', 'С видом на океан', 'Мұхит көрінісі'), const LText('Picture window', 'Панорамное окно', 'Панорамалық терезе'), base + 300),
      Cabin(const LText('Balcony', 'С балконом', 'Балконды'), const LText('Private balcony', 'Собственный балкон', 'Жеке балкон'), base + 700),
      Cabin(const LText('Suite', 'Сьют', 'Сьют'), const LText('Separate lounge', 'Отдельная гостиная', 'Бөлек қонақ бөлмесі'), base + 1900),
    ];

final kCruises = <Cruise>[
  Cruise(
    id: 'aegean',
    region: 'mediterranean',
    name: const LText('Aegean Horizon', 'Aegean Horizon', 'Aegean Horizon'),
    ports: const LText('Athens → Mykonos → Santorini', 'Афины → Миконос → Санторини', 'Афины → Миконос → Санторини'),
    fullRoute: const LText('Athens → Mykonos → Santorini → Athens', 'Афины → Миконос → Санторини → Афины', 'Афины → Миконос → Санторини → Афины'),
    departure: const LText('Round trip from Athens', 'Круиз из Афин и обратно', 'Афиныдан бастап қайта оралу'),
    image: 'assets/images/cruise_mediterranean.jpg',
    routeMap: 'assets/images/route_aegean.png',
    start: DateTime(2027, 6, 12),
    end: DateTime(2027, 6, 19),
    price: 1790,
    cabins: _cabins(1790),
  ),
  Cruise(
    id: 'riviera',
    region: 'mediterranean',
    name: const LText('Riviera Classic', 'Riviera Classic', 'Riviera Classic'),
    ports: const LText('Barcelona → Marseille → Genoa', 'Барселона → Марсель → Генуя', 'Барселона → Марсель → Генуя'),
    fullRoute: const LText('Barcelona → Marseille → Genoa → Barcelona', 'Барселона → Марсель → Генуя → Барселона', 'Барселона → Марсель → Генуя → Барселона'),
    departure: const LText('Round trip from Barcelona', 'Круиз из Барселоны и обратно', 'Барселонадан бастап қайта оралу'),
    image: 'assets/images/cruise_riviera.jpg',
    start: DateTime(2027, 7, 3),
    end: DateTime(2027, 7, 10),
    price: 1990,
    cabins: _cabins(1990),
  ),
  Cruise(
    id: 'coral',
    region: 'caribbean',
    name: const LText('Coral Meridian', 'Coral Meridian', 'Coral Meridian'),
    ports: const LText('Miami → Nassau → Cozumel', 'Майами → Нассау → Косумель', 'Майами → Нассау → Косумель'),
    fullRoute: const LText('Miami → Nassau → Cozumel → Miami', 'Майами → Нассау → Косумель → Майами', 'Майами → Нассау → Косумель → Майами'),
    departure: const LText('Round trip from Miami', 'Круиз из Майами и обратно', 'Майамиден бастап қайта оралу'),
    image: 'assets/images/cruise_caribbean.jpg',
    start: DateTime(2027, 2, 6),
    end: DateTime(2027, 2, 13),
    price: 1490,
    cabins: _cabins(1490),
  ),
  Cruise(
    id: 'island',
    region: 'caribbean',
    name: const LText('Island Hopper', 'Island Hopper', 'Island Hopper'),
    ports: const LText('San Juan → St Lucia → Barbados', 'Сан-Хуан → Сент-Люсия → Барбадос', 'Сан-Хуан → Сент-Люсия → Барбадос'),
    fullRoute: const LText('San Juan → St Lucia → Barbados → San Juan', 'Сан-Хуан → Сент-Люсия → Барбадос → Сан-Хуан', 'Сан-Хуан → Сент-Люсия → Барбадос → Сан-Хуан'),
    departure: const LText('Round trip from San Juan', 'Круиз из Сан-Хуана и обратно', 'Сан-Хуаннан бастап қайта оралу'),
    image: 'assets/images/cruise_caribbean_2.jpg',
    start: DateTime(2027, 3, 13),
    end: DateTime(2027, 3, 20),
    price: 1650,
    cabins: _cabins(1650),
  ),
  Cruise(
    id: 'lantern',
    region: 'asia',
    name: const LText('Pacific Lantern', 'Pacific Lantern', 'Pacific Lantern'),
    ports: const LText('Singapore → Penang → Phuket', 'Сингапур → Пенанг → Пхукет', 'Сингапур → Пенанг → Пхукет'),
    fullRoute: const LText('Singapore → Penang → Phuket → Singapore', 'Сингапур → Пенанг → Пхукет → Сингапур', 'Сингапур → Пенанг → Пхукет → Сингапур'),
    departure: const LText('Round trip from Singapore', 'Круиз из Сингапура и обратно', 'Сингапурдан бастап қайта оралу'),
    image: 'assets/images/cruise_asia.jpg',
    start: DateTime(2027, 1, 9),
    end: DateTime(2027, 1, 15),
    price: 1380,
    cabins: _cabins(1380),
  ),
  Cruise(
    id: 'andaman',
    region: 'asia',
    name: const LText('Andaman Pearl', 'Andaman Pearl', 'Andaman Pearl'),
    ports: const LText('Phuket → Langkawi → Krabi', 'Пхукет → Лангкави → Краби', 'Пхукет → Лангкави → Краби'),
    fullRoute: const LText('Phuket → Langkawi → Krabi → Phuket', 'Пхукет → Лангкави → Краби → Пхукет', 'Пхукет → Лангкави → Краби → Пхукет'),
    departure: const LText('Round trip from Phuket', 'Круиз из Пхукета и обратно', 'Пхукеттен бастап қайта оралу'),
    image: 'assets/images/cruise_asia_2.jpg',
    start: DateTime(2027, 11, 6),
    end: DateTime(2027, 11, 12),
    price: 1520,
    cabins: _cabins(1520),
  ),
];

const kCruiseRegions = ['mediterranean', 'caribbean', 'asia'];

// ---------------------------------------------------------------------------
// Flights
// ---------------------------------------------------------------------------
const kAirports = <Airport>[
  Airport('ALA', LText('Almaty', 'Алматы', 'Алматы')),
  Airport('NQZ', LText('Astana', 'Астана', 'Астана')),
  Airport('NRT', LText('Tokyo', 'Токио', 'Токио')),
  Airport('CDG', LText('Paris', 'Париж', 'Париж')),
  Airport('ATH', LText('Athens', 'Афины', 'Афины')),
  Airport('JTR', LText('Santorini', 'Санторини', 'Санторини')),
  Airport('DXB', LText('Dubai', 'Дубай', 'Дубай')),
  Airport('MLE', LText('Malé', 'Мале', 'Мале')),
  Airport('ZRH', LText('Zurich', 'Цюрих', 'Цюрих')),
];

Airport airportByCode(String c) => kAirports.firstWhere((a) => a.code == c, orElse: () => kAirports.first);

const _icn = Airport('ICN', LText('Seoul', 'Сеул', 'Сеул'));
const _ist = Airport('IST', LText('Istanbul', 'Стамбул', 'Стамбул'));

/// Demo fares shaped after the Figma "Flight results" frame.
const kFlights = <Flight>[
  Flight(id: 'ke', airline: 'Korean Air', code: 'KE', depart: '08:40', arrive: '23:00', minutes: 620, stops: 1, price: 640,
      via: _icn, flightNo1: 'KE 992', flightNo2: 'KE 705', viaArrive: '17:55', connectionMin: 85),
  Flight(id: 'oz', airline: 'Asiana Airlines', code: 'OZ', depart: '10:05', arrive: '00:25', arriveNote: '+1', minutes: 620, stops: 1, price: 712,
      via: _icn, flightNo1: 'OZ 578', flightNo2: 'OZ 106', viaArrive: '19:10', connectionMin: 95),
  Flight(id: 'kc', airline: 'Air Astana', code: 'KC', depart: '06:55', arrive: '22:35', minutes: 700, stops: 1, price: 758,
      via: _ist, flightNo1: 'KC 911', flightNo2: 'TK 52', viaArrive: '11:05', connectionMin: 120),
];

// ---------------------------------------------------------------------------
// Hotels
// ---------------------------------------------------------------------------
const _boutique = LText('BOUTIQUE HOTEL', 'БУТИК-ОТЕЛЬ', 'БУТИК-ҚОНАҚҮЙ');
const _breakfast = LText('Breakfast included', 'Завтрак включён', 'Таңғы ас кіреді');

const kHotels = <Hotel>[
  Hotel(
    id: 'caldera',
    destinationId: 'santorini',
    name: LText.all('Caldera House'),
    location: LText('Oia, Santorini', 'Ия, Санторини', 'Ия, Санторини'),
    kind: _boutique,
    perk: _breakfast,
    image: 'assets/images/santorini.jpg',
    gallery: ['assets/images/hotel_room.jpg', 'assets/images/hotel_pool.jpg', 'assets/images/hotel_breakfast.jpg'],
    rating: 4.9,
    price: 380,
    tags: ['beachfront', 'spa'],
    rooms: [
      Room(LText('Caldera King', 'Caldera King', 'Caldera King'), LText('2 guests', '2 гостя', '2 қонақ'), 380),
      Room(LText('Pool Suite', 'Сьют с бассейном', 'Бассейні бар сьют'), LText('2 guests', '2 гостя', '2 қонақ'), 540),
    ],
    review: Review('Maya R.', 5,
        LText('We watched the sunset from our terrace every evening.', 'Каждый вечер мы встречали закат на нашей террасе.', 'Әр кеш сайын террасамыздан күн батуын тамашаладық.'),
        LText('Stayed in May 2026', 'Отдыхала в мае 2026', '2026 жылдың мамырында тұрды')),
  ),
  Hotel(
    id: 'lagoon',
    destinationId: 'maldives',
    name: LText.all('Lagoon Atelier'),
    location: LText('Baa Atoll, Maldives', 'Атолл Баа, Мальдивы', 'Баа атоллы, Мальдив'),
    kind: LText('OVERWATER VILLAS', 'ВИЛЛЫ НАД ВОДОЙ', 'СУ ҮСТІНДЕГІ ВИЛЛАЛАР'),
    perk: LText('Half board', 'Полупансион', 'Жартылай пансион'),
    image: 'assets/images/maldives.jpg',
    gallery: ['assets/images/onboarding_maldives.jpg', 'assets/images/maldives.jpg', 'assets/images/hotel_pool.jpg'],
    rating: 4.9,
    price: 790,
    tags: ['beachfront', 'spa'],
    rooms: [
      Room(LText('Lagoon Villa', 'Вилла в лагуне', 'Лагунадағы вилла'), LText('2 guests', '2 гостя', '2 қонақ'), 790),
      Room(LText('Sunset Pool Villa', 'Вилла с бассейном', 'Бассейні бар вилла'), LText('3 guests', '3 гостя', '3 қонақ'), 1120),
    ],
    review: Review('Arman D.', 5,
        LText('Snorkelling straight from our deck — pure magic.', 'Плавали с маской прямо с нашей террасы — настоящее волшебство.', 'Террасамыздан тура суға түсіп, маскамен жүздік — нағыз ғажайып.'),
        LText('Stayed in February 2026', 'Отдыхал в феврале 2026', '2026 жылдың ақпанында тұрды')),
  ),
  Hotel(
    id: 'leftbank',
    destinationId: 'paris',
    name: LText.all('Left Bank Maison'),
    location: LText('Paris, France', 'Париж, Франция', 'Париж, Франция'),
    kind: _boutique,
    perk: _breakfast,
    image: 'assets/images/hotel_left_bank.jpg',
    gallery: ['assets/images/paris.jpg', 'assets/images/hotel_left_bank.jpg', 'assets/images/hotel_room.jpg'],
    rating: 4.8,
    price: 420,
    tags: ['spa'],
    rooms: [
      Room(LText('Classic Double', 'Классический двухместный', 'Классикалық екі орындық'), LText('2 guests', '2 гостя', '2 қонақ'), 420),
      Room(LText('Eiffel View Suite', 'Сьют с видом на Эйфелеву башню', 'Эйфель мұнарасына қарайтын сьют'), LText('2 guests', '2 гостя', '2 қонақ'), 610),
    ],
    review: Review('Claire B.', 4.8,
        LText('Quiet courtyard, perfect croissants, walkable to everything.', 'Тихий двор, идеальные круассаны, всё в шаговой доступности.', 'Тыныш аула, тамаша круассандар, бәрі жаяу жетерлік жерде.'),
        LText('Stayed in May 2026', 'Отдыхала в мае 2026', '2026 жылдың мамырында тұрды')),
  ),
  Hotel(
    id: 'marina',
    destinationId: 'dubai',
    name: LText.all('Marina Palms'),
    location: LText('Dubai Marina, UAE', 'Дубай Марина, ОАЭ', 'Дубай Марина, БАӘ'),
    kind: LText('BEACH RESORT', 'ПЛЯЖНЫЙ КУРОРТ', 'ЖАҒАЖАЙ КУРОРТЫ'),
    perk: _breakfast,
    image: 'assets/images/hotel_dubai.jpg',
    gallery: ['assets/images/dubai.jpg', 'assets/images/hotel_dubai.jpg', 'assets/images/hotel_breakfast.jpg'],
    rating: 4.7,
    price: 460,
    tags: ['beachfront'],
    rooms: [
      Room(LText('Deluxe King', 'Делюкс King', 'Делюкс King'), LText('2 guests', '2 гостя', '2 қонақ'), 460),
      Room(LText('Skyline Suite', 'Сьют с видом на город', 'Қалаға қарайтын сьют'), LText('3 guests', '3 гостя', '3 қонақ'), 720),
    ],
    review: Review('Saule N.', 4.7,
        LText('Infinity pool views over the marina were incredible.', 'Вид из бассейна на марину — потрясающий.', 'Бассейннен маринаға қараған көрініс керемет.'),
        LText('Stayed in January 2026', 'Отдыхала в январе 2026', '2026 жылдың қаңтарында тұрды')),
  ),
];

Hotel hotelById(String id) => kHotels.firstWhere((h) => h.id == id, orElse: () => kHotels.first);

Hotel hotelForDestination(String destId) =>
    kHotels.firstWhere((h) => h.destinationId == destId, orElse: () => kHotels.first);

// ---------------------------------------------------------------------------
// Planner data (solo planner, AI planner, Smart Budget)
// ---------------------------------------------------------------------------
/// Per-destination demo costs in USD: [return flight, stay per night].
const kTripCosts = <String, List<int>>{
  'santorini': [280, 320],
  'maldives': [720, 650],
  'paris': [390, 300],
  'tokyo': [640, 220],
  'swiss': [420, 280],
  'dubai': [310, 260],
};

const _santoriniPlan = [
  ItineraryDay(LText('Arrive in Oia', 'Прибытие в Ию', 'Ияға келу'),
      LText('Check in and catch the sunset from the castle ruins.', 'Заселение и закат у руин крепости.', 'Орналасып, қамал қирандыларынан күн батуын тамашалаңыз.')),
  ItineraryDay(LText('Walk the caldera', 'Прогулка по кальдере', 'Кальдерамен серуен'),
      LText('Follow the Fira to Oia trail, then stop for lunch.', 'Пройдите тропу из Фиры в Ию и остановитесь на обед.', 'Фирадан Ияға дейінгі соқпақпен жүріп, түскі асқа тоқтаңыз.')),
  ItineraryDay(LText('Beaches and villages', 'Пляжи и деревни', 'Жағажайлар мен ауылдар'),
      LText('Visit Akrotiri and swim at Perissa Beach.', 'Посетите Акротири и искупайтесь на пляже Периса.', 'Акротириге барып, Периса жағажайында шомылыңыз.')),
  ItineraryDay(LText('A slow final morning', 'Неспешное последнее утро', 'Асықпайтын соңғы таң'),
      LText('Have breakfast with a view before heading home.', 'Позавтракайте с видом перед отъездом.', 'Үйге қайтар алдында көрікті жерде таңғы ас ішіңіз.')),
];

const _parisPlan = [
  ItineraryDay(LText('Arrive on the Left Bank', 'Прибытие на Левый берег', 'Сол жағалауға келу'),
      LText('Check in and stroll to the Seine at golden hour.', 'Заселение и прогулка к Сене в золотой час.', 'Орналасып, алтын сағатта Сенаға серуендеңіз.')),
  ItineraryDay(LText('Museums and cafés', 'Музеи и кафе', 'Мұражайлар мен кафелер'),
      LText('Musée d’Orsay in the morning, a long lunch after.', 'Утром музей Орсе, затем долгий обед.', 'Таңертең Орсе мұражайы, кейін ұзақ түскі ас.')),
  ItineraryDay(LText('Montmartre', 'Монмартр', 'Монмартр'),
      LText('Artists’ square and a view from Sacré-Cœur.', 'Площадь художников и вид с Сакре-Кёр.', 'Суретшілер алаңы және Сакре-Кёрден көрініс.')),
  ItineraryDay(LText('Market morning', 'Утро на рынке', 'Базардағы таң'),
      LText('Croissants and a market walk before your flight.', 'Круассаны и рынок перед вылетом.', 'Ұшар алдында круассан және базармен серуен.')),
];

const _tokyoPlan = [
  ItineraryDay(LText('Arrive in Tokyo', 'Прибытие в Токио', 'Токиоға келу'),
      LText('Check in and explore Shibuya after dark.', 'Заселение и вечерняя Сибуя.', 'Орналасып, кешкі Сибуяны аралаңыз.')),
  ItineraryDay(LText('Old Tokyo', 'Старый Токио', 'Ескі Токио'),
      LText('Asakusa temples and a river cruise.', 'Храмы Асакусы и прогулка по реке.', 'Асакуса ғибадатханалары және өзенмен серуен.')),
  ItineraryDay(LText('Food and design', 'Еда и дизайн', 'Тағам және дизайн'),
      LText('Tsukiji outer market and Ginza galleries.', 'Внешний рынок Цукидзи и галереи Гиндзы.', 'Цукидзи сыртқы базары және Гиндза галереялары.')),
  ItineraryDay(LText('A quiet last morning', 'Тихое последнее утро', 'Тыныш соңғы таң'),
      LText('Meiji Shrine walk before heading home.', 'Прогулка к святилищу Мэйдзи перед отъездом.', 'Қайтар алдында Мэйдзи ғибадатханасына серуен.')),
];

const _genericPlan = [
  ItineraryDay(LText('Arrive and settle in', 'Прибытие и заселение', 'Келу және орналасу'),
      LText('Check in and take an easy evening walk.', 'Заселение и лёгкая вечерняя прогулка.', 'Орналасып, кешкі жеңіл серуенге шығыңыз.')),
  ItineraryDay(LText('The highlights', 'Главные места', 'Басты орындар'),
      LText('A guided walk past the must-see sights.', 'Экскурсия по главным достопримечательностям.', 'Басты көрікті жерлерге экскурсия.')),
  ItineraryDay(LText('At your own pace', 'В своём темпе', 'Өз қарқыныңызбен'),
      LText('A free day for the things you love most.', 'Свободный день для любимых занятий.', 'Сүйікті істеріңізге арналған бос күн.')),
  ItineraryDay(LText('A slow final morning', 'Неспешное последнее утро', 'Асықпайтын соңғы таң'),
      LText('Breakfast with a view before heading home.', 'Завтрак с видом перед отъездом.', 'Қайтар алдында көрікті жерде таңғы ас.')),
];

const _extraDay = ItineraryDay(LText('A day to explore', 'День для открытий', 'Ашылу күні'),
    LText('Wander, rest, or book a local experience.', 'Гуляйте, отдыхайте или выберите местную экскурсию.', 'Серуендеңіз, демалыңыз немесе жергілікті экскурсия таңдаңыз.'));

List<ItineraryDay> planDaysFor(String destId, int days) {
  final base = switch (destId) {
    'santorini' => _santoriniPlan,
    'paris' => _parisPlan,
    'tokyo' => _tokyoPlan,
    _ => _genericPlan,
  };
  if (days <= 1) return [base.first];
  if (days <= base.length) {
    return [...base.take(days - 1), base.last];
  }
  return [...base.take(base.length - 1), for (var i = 0; i < days - base.length; i++) _extraDay, base.last];
}

TripPlan buildPlan(String destId, int days, DateTime start, int budget) {
  final c = kTripCosts[destId] ?? const [400, 250];
  return TripPlan(
    destinationId: destId,
    days: days,
    start: start,
    budget: budget,
    flights: c[0],
    stay: c[1] * (days - 1 < 1 ? 1 : days - 1),
    food: 75 * days,
    activities: 50 * days,
    items: planDaysFor(destId, days),
  );
}

// ---------------------------------------------------------------------------
// Bookings & checklist seed
// ---------------------------------------------------------------------------
final kSeedBookings = <Booking>[
  Booking(
    ref: 'WF–2841',
    title: kTours[0].title,
    destination: const LText('Japan', 'Япония', 'Жапония'),
    kind: const LText('SMALL GROUP TOUR', 'ТУР В МИНИ-ГРУППЕ', 'ШАҒЫН ТОППЕН ТУР'),
    image: 'assets/images/japan_blossom.jpg',
    start: DateTime(2027, 3, 27),
    end: DateTime(2027, 4, 5),
    travelers: 1,
    status: BookingStatus.confirmed,
    total: 3370,
    tourId: 'japan',
  ),
  Booking(
    ref: 'WF–5176',
    title: kTours[1].title,
    destination: const LText('Switzerland', 'Швейцария', 'Швейцария'),
    kind: const LText('SMALL GROUP TOUR', 'ТУР В МИНИ-ГРУППЕ', 'ШАҒЫН ТОППЕН ТУР'),
    image: 'assets/images/swiss_alps.jpg',
    start: DateTime(2027, 6, 12),
    end: DateTime(2027, 6, 19),
    travelers: 2,
    status: BookingStatus.pending,
    total: 5240,
    tourId: 'swiss',
  ),
  Booking(
    ref: 'WF–1724',
    title: const LText('Paris weekend', 'Выходные в Париже', 'Париждегі демалыс'),
    destination: const LText('Paris', 'Париж', 'Париж'),
    kind: const LText('CITY BREAK', 'ГОРОДСКОЙ ОТДЫХ', 'ҚАЛАДАҒЫ ДЕМАЛЫС'),
    image: 'assets/images/paris.jpg',
    start: DateTime(2026, 5, 16),
    end: DateTime(2026, 5, 21),
    travelers: 2,
    status: BookingStatus.completed,
    total: 2980,
  ),
  Booking(
    ref: 'WF–0936',
    title: const LText('Greek island escape', 'Отдых на греческих островах', 'Грек аралдарындағы демалыс'),
    destination: const LText('Greece', 'Греция', 'Грекия'),
    kind: const LText('ISLAND STAY', 'ОТДЫХ НА ОСТРОВЕ', 'АРАЛДАҒЫ ДЕМАЛЫС'),
    image: 'assets/images/santorini.jpg',
    start: DateTime(2025, 9, 3),
    end: DateTime(2025, 9, 10),
    travelers: 2,
    status: BookingStatus.completed,
    total: 3460,
  ),
];

List<ChecklistItem> seedChecklist() => [
      ChecklistItem(label: const LText('Check passport validity', 'Проверить срок действия паспорта', 'Төлқұжаттың мерзімін тексеру'), section: 0, done: true),
      ChecklistItem(label: const LText('Book flights', 'Забронировать авиабилеты', 'Әуе билеттерін брондау'), section: 0, done: true),
      ChecklistItem(label: const LText('Reserve your hotel', 'Забронировать отель', 'Қонақүйді брондау'), section: 0, done: true),
      ChecklistItem(label: const LText('Buy travel insurance', 'Оформить страховку', 'Сапар сақтандыруын рәсімдеу'), section: 0),
      ChecklistItem(label: const LText('Download offline maps', 'Скачать офлайн-карты', 'Офлайн карталарды жүктеу'), section: 1),
      ChecklistItem(label: const LText('Pack a power adapter', 'Взять переходник для розетки', 'Розетка адаптерін алу'), section: 1),
    ];

/// Demo-only offers shown from the WAYFA Exclusive banner.
class Offer {
  final LText title;
  final LText detail;
  final String code;
  const Offer(this.title, this.detail, this.code);
}

const kOffers = [
  Offer(LText('Spring blossom saving', 'Скидка на цветение сакуры', 'Сакура маусымына жеңілдік'),
      LText('\$100 off Japan Cherry Blossom', '−\$100 на тур «Цветение сакуры»', '«Сакура гүлдеуі» турына −\$100'), 'BLOOM100'),
  Offer(LText('Early access 2027', 'Ранний доступ 2027', '2027 ерте қолжетімділік'),
      LText('10% off select stays and tours', '10% на избранные отели и туры', 'Таңдаулы қонақүйлер мен турларға 10%'), 'WAYFA10'),
];
