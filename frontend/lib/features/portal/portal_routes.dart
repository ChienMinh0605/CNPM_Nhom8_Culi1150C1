import 'package:flutter/foundation.dart' show ValueKey;
import 'package:go_router/go_router.dart';

import 'artifact_detail_page.dart';
import 'artifact_search_page.dart';
import 'exhibition_page.dart';
import 'exhibitions_page.dart';
import 'timeline_page.dart';
import 'visit_info_page.dart';
import 'zones_page.dart';

/// Các trang của cổng công khai (E04), ai cũng mở được. Trang có tham số
/// khóa theo đường dẫn để đổi tham số thì dựng trang mới.
final List<RouteBase> portalRoutes = [
  GoRoute(
    path: '/tham-quan',
    builder: (context, state) => const VisitInfoPage(),
  ),
  GoRoute(
    path: '/khu-trung-bay',
    builder: (context, state) => const PublicZonesPage(),
  ),
  GoRoute(
    path: '/khu-trung-bay/:id',
    builder: (context, state) => PublicZonePage(
      key: ValueKey(state.uri.toString()),
      id: int.tryParse(state.pathParameters['id']!) ?? 0,
    ),
  ),
  GoRoute(
    path: '/tim-kiem',
    builder: (context, state) => ArtifactSearchPage(
      key: ValueKey(state.uri.toString()),
      q: state.uri.queryParameters['q'] ?? '',
      zoneId: int.tryParse(state.uri.queryParameters['khu'] ?? ''),
    ),
  ),
  GoRoute(
    path: '/hien-vat/:code',
    builder: (context, state) => ArtifactDetailPage(
      key: ValueKey(state.uri.toString()),
      code: state.pathParameters['code']!,
      tour: state.uri.queryParameters['lo-trinh']?.split(',') ?? const [],
    ),
  ),
  GoRoute(
    path: '/dong-thoi-gian',
    builder: (context, state) => TimelinePage(
      key: ValueKey(state.uri.toString()),
      code: state.uri.queryParameters['ma'],
    ),
  ),
  GoRoute(
    path: '/trien-lam',
    builder: (context, state) => const ExhibitionsPage(),
  ),
  GoRoute(
    path: '/trien-lam/:id',
    builder: (context, state) => ExhibitionPage(
      key: ValueKey(state.uri.toString()),
      id: int.tryParse(state.pathParameters['id']!) ?? 0,
    ),
  ),
];
