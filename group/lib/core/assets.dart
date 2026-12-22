abstract final class AppImages {
  static const _p = 'assets/images';
  static const onboardingCity = '$_p/onboarding_city.jpg';
  static const onboardingNewspaper = '$_p/onboarding_newspaper.jpg';
  static const newsroom = '$_p/newsroom.jpg';
  static const marketSquare = '$_p/market_square.jpg';
  static const dataCenter = '$_p/data_center.jpg';
  static const clinicLab = '$_p/clinic_lab.jpg';
  static const artGallery = '$_p/art_gallery.jpg';
  static const councilLibrary = '$_p/council_library.jpg';
  static const climateTalks = '$_p/climate_talks.jpg';
  static const heatStation = '$_p/heat_station.jpg';
  static const freightHarbor = '$_p/freight_harbor.jpg';
  static const railLink = '$_p/rail_link.jpg';
  static const chipLab = '$_p/chip_lab.jpg';
  static const cityCouncil = '$_p/city_council.jpg';
  static const businessDistrict = '$_p/business_district.jpg';
  static const sportsTrack = '$_p/sports_track.jpg';
  static const windFarm = '$_p/wind_farm.jpg';
  static const reservoir = '$_p/reservoir.jpg';

  static const categoryCovers = <String, String>{
    'business': businessDistrict,
    'technology': chipLab,
    'sports': sportsTrack,
    'health': clinicLab,
    'science': windFarm,
    'entertainment': artGallery,
    'general': marketSquare,
  };

  static const _fallbackByCategory = <String, List<String>>{
    'business': [businessDistrict, freightHarbor],
    'technology': [chipLab, dataCenter],
    'sports': [sportsTrack],
    'health': [clinicLab, heatStation],
    'science': [windFarm, reservoir, climateTalks],
    'entertainment': [artGallery],
    'general': [marketSquare, cityCouncil, railLink, councilLibrary, newsroom],
  };

  static const _all = [
    marketSquare, cityCouncil, railLink, councilLibrary, newsroom, chipLab,
    dataCenter, clinicLab, heatStation, windFarm, reservoir, climateTalks,
    artGallery, businessDistrict, freightHarbor, sportsTrack,
  ];

  static String fallbackFor(String seed, [String? category]) {
    final pool = _fallbackByCategory[category] ?? _all;
    return pool[seed.hashCode.abs() % pool.length];
  }
}

abstract final class AppIcons {
  static const _p = 'assets/icons';
  static const home = '$_p/house.svg';
  static const compass = '$_p/compass.svg';
  static const bookmark = '$_p/bookmark.svg';
  static const bookmarkFilled = '$_p/bookmark-filled.svg';
  static const user = '$_p/user.svg';
  static const search = '$_p/search.svg';
  static const filter = '$_p/sliders-horizontal.svg';
  static const bell = '$_p/bell.svg';
  static const share = '$_p/share.svg';
  static const arrowLeft = '$_p/arrow-left.svg';
  static const arrowRight = '$_p/arrow-right.svg';
  static const close = '$_p/x.svg';
  static const chevronRight = '$_p/chevron-right.svg';
  static const chevronLeft = '$_p/chevron-left.svg';
  static const chevronDown = '$_p/chevron-down.svg';
  static const more = '$_p/ellipsis.svg';
  static const textSize = '$_p/a-large-small.svg';
  static const wifiOff = '$_p/wifi-off.svg';
  static const alert = '$_p/circle-alert.svg';
  static const clock = '$_p/clock.svg';
  static const history = '$_p/history.svg';
  static const lock = '$_p/lock.svg';
  static const externalLink = '$_p/external-link.svg';
  static const check = '$_p/check.svg';
  static const trash = '$_p/trash-2.svg';
  static const camera = '$_p/camera.svg';
  static const mail = '$_p/mail.svg';
  static const eye = '$_p/eye.svg';
  static const eyeOff = '$_p/eye-off.svg';
  static const document = '$_p/file-text.svg';
  static const settings = '$_p/settings.svg';
  static const refresh = '$_p/rotate-cw.svg';

  static const general = '$_p/newspaper.svg';
  static const business = '$_p/briefcase.svg';
  static const technology = '$_p/cpu.svg';
  static const sports = '$_p/volleyball.svg';
  static const health = '$_p/heart-pulse.svg';
  static const science = '$_p/flask-conical.svg';
  static const entertainment = '$_p/tv-minimal-play.svg';
}
