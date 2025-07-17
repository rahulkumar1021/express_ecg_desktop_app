// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ecg_capture_contract.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ECGCaptureData extends ECGCaptureData {
  @override
  final ScreenState state;
  @override
  final bool isConnected;
  @override
  final bool isConnecting;
  @override
  final String? errorMessage;
  @override
  final bool isEcgGenerating;

  factory _$ECGCaptureData([void Function(ECGCaptureDataBuilder)? updates]) =>
      (ECGCaptureDataBuilder()..update(updates))._build();

  _$ECGCaptureData._(
      {required this.state,
      required this.isConnected,
      required this.isConnecting,
      this.errorMessage,
      required this.isEcgGenerating})
      : super._();
  @override
  ECGCaptureData rebuild(void Function(ECGCaptureDataBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ECGCaptureDataBuilder toBuilder() => ECGCaptureDataBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ECGCaptureData &&
        state == other.state &&
        isConnected == other.isConnected &&
        isConnecting == other.isConnecting &&
        errorMessage == other.errorMessage &&
        isEcgGenerating == other.isEcgGenerating;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, state.hashCode);
    _$hash = $jc(_$hash, isConnected.hashCode);
    _$hash = $jc(_$hash, isConnecting.hashCode);
    _$hash = $jc(_$hash, errorMessage.hashCode);
    _$hash = $jc(_$hash, isEcgGenerating.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ECGCaptureData')
          ..add('state', state)
          ..add('isConnected', isConnected)
          ..add('isConnecting', isConnecting)
          ..add('errorMessage', errorMessage)
          ..add('isEcgGenerating', isEcgGenerating))
        .toString();
  }
}

class ECGCaptureDataBuilder
    implements Builder<ECGCaptureData, ECGCaptureDataBuilder> {
  _$ECGCaptureData? _$v;

  ScreenState? _state;
  ScreenState? get state => _$this._state;
  set state(ScreenState? state) => _$this._state = state;

  bool? _isConnected;
  bool? get isConnected => _$this._isConnected;
  set isConnected(bool? isConnected) => _$this._isConnected = isConnected;

  bool? _isConnecting;
  bool? get isConnecting => _$this._isConnecting;
  set isConnecting(bool? isConnecting) => _$this._isConnecting = isConnecting;

  String? _errorMessage;
  String? get errorMessage => _$this._errorMessage;
  set errorMessage(String? errorMessage) => _$this._errorMessage = errorMessage;

  bool? _isEcgGenerating;
  bool? get isEcgGenerating => _$this._isEcgGenerating;
  set isEcgGenerating(bool? isEcgGenerating) =>
      _$this._isEcgGenerating = isEcgGenerating;

  ECGCaptureDataBuilder();

  ECGCaptureDataBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _state = $v.state;
      _isConnected = $v.isConnected;
      _isConnecting = $v.isConnecting;
      _errorMessage = $v.errorMessage;
      _isEcgGenerating = $v.isEcgGenerating;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ECGCaptureData other) {
    _$v = other as _$ECGCaptureData;
  }

  @override
  void update(void Function(ECGCaptureDataBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ECGCaptureData build() => _build();

  _$ECGCaptureData _build() {
    final _$result = _$v ??
        _$ECGCaptureData._(
          state: BuiltValueNullFieldError.checkNotNull(
              state, r'ECGCaptureData', 'state'),
          isConnected: BuiltValueNullFieldError.checkNotNull(
              isConnected, r'ECGCaptureData', 'isConnected'),
          isConnecting: BuiltValueNullFieldError.checkNotNull(
              isConnecting, r'ECGCaptureData', 'isConnecting'),
          errorMessage: errorMessage,
          isEcgGenerating: BuiltValueNullFieldError.checkNotNull(
              isEcgGenerating, r'ECGCaptureData', 'isEcgGenerating'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
