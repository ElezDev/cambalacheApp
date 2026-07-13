import '../core/constants/api_config.dart';
import '../core/network/api_client.dart';
import '../core/network/api_exception.dart';
import '../models/api_response.dart';
import '../models/item.dart';
import '../models/proposal.dart';

class ProposalService {
  final _client = ApiClient.instance;

  Future<List<Proposal>> fetchSent() async {
    final response = await _client.get<Map<String, dynamic>>('/proposals/sent');
    return _parseList(response.data);
  }

  Future<List<Proposal>> fetchReceived() async {
    final response =
        await _client.get<Map<String, dynamic>>('/proposals/received');
    return _parseList(response.data);
  }

  Future<Proposal> create({
    required int offeredItemId,
    required int requestedItemId,
    String? message,
  }) async {
    final response = await _client.post<Map<String, dynamic>>(
      '/proposals',
      data: {
        'offered_item_id': offeredItemId,
        'requested_item_id': requestedItemId,
        if (message != null) 'message': message,
      },
    );
    final api = ApiResponse.fromJson(response.data!, (d) => d);
    if (!api.success) throw ApiException(api.message, errors: api.errors);
    final data = api.data as Map<String, dynamic>;
    return _mapProposal(data['proposal'] as Map<String, dynamic>);
  }

  Future<void> accept(int id) => _patch(id, 'accept');
  Future<void> reject(int id) => _patch(id, 'reject');
  Future<void> complete(int id) => _patch(id, 'complete');

  Future<void> _patch(int id, String action) async {
    final response = await _client.patch<Map<String, dynamic>>(
      '/proposals/$id/$action',
    );
    final api = ApiResponse.fromJson(response.data!, (d) => d);
    if (!api.success) throw ApiException(api.message);
  }

  List<Proposal> _parseList(Map<String, dynamic>? json) {
    final api = ApiResponse.fromJson(json!, (d) => d);
    if (!api.success) throw ApiException(api.message);
    final data = api.data;
    final list = data is Map<String, dynamic>
        ? (data['proposals'] as List<dynamic>? ?? [])
        : data as List<dynamic>? ?? [];
    return list
        .map((e) => _mapProposal(e as Map<String, dynamic>))
        .toList();
  }

  Proposal _mapProposal(Map<String, dynamic> json) {
    final p = Proposal.fromJson(json);
    return Proposal(
      id: p.id,
      status: p.status,
      message: p.message,
      meetingPoint: p.meetingPoint,
      meetingDate: p.meetingDate,
      proposer: p.proposer,
      receiver: p.receiver,
      offeredItem: p.offeredItem != null ? _mapItem(p.offeredItem!) : null,
      requestedItem:
          p.requestedItem != null ? _mapItem(p.requestedItem!) : null,
      createdAt: p.createdAt,
    );
  }

  Item _mapItem(Item item) {
    return Item(
      id: item.id,
      title: item.title,
      description: item.description,
      condition: item.condition,
      status: item.status,
      wantsDescription: item.wantsDescription,
      isOpenToOffers: item.isOpenToOffers,
      latitude: item.latitude,
      longitude: item.longitude,
      city: item.city,
      viewsCount: item.viewsCount,
      distance: item.distance,
      user: item.user,
      category: item.category,
      images: item.images
          .map(
            (img) => ItemImage(
              id: img.id,
              url: ApiConfig.resolveImageUrl(img.url),
              order: img.order,
              isPrimary: img.isPrimary,
            ),
          )
          .toList(),
      createdAt: item.createdAt,
    );
  }
}
