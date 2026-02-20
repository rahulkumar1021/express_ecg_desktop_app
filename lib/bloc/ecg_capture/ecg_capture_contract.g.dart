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
  @override
  final WebViewController? webViewController;
  @override
  final List<MeasurementsModel>? measurementsModel;
  @override
  final String? rawEcgData;
  @override
  final String? ecgImage;
  @override
  final bool isDeviceConnected;
  @override
  final bool isDeviceDataStreaming;
  @override
  final String? deviceId;
  @override
  final bool showDeviceIdError;

  factory _$ECGCaptureData([void Function(ECGCaptureDataBuilder)? updates]) =>
      (ECGCaptureDataBuilder()..update(updates))._build();

  _$ECGCaptureData._(
      {required this.state,
      required this.isConnected,
      required this.isConnecting,
      this.errorMessage,
      required this.isEcgGenerating,
      this.webViewController,
      this.measurementsModel,
      this.rawEcgData,
      this.ecgImage,
      required this.isDeviceConnected,
      required this.isDeviceDataStreaming,
      this.deviceId,
      required this.showDeviceIdError})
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
        isEcgGenerating == other.isEcgGenerating &&
        webViewController == other.webViewController &&
        measurementsModel == other.measurementsModel &&
        rawEcgData == other.rawEcgData &&
        ecgImage == other.ecgImage &&
        isDeviceConnected == other.isDeviceConnected &&
        isDeviceDataStreaming == other.isDeviceDataStreaming &&
        deviceId == other.deviceId &&
        showDeviceIdError == other.showDeviceIdError;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, state.hashCode);
    _$hash = $jc(_$hash, isConnected.hashCode);
    _$hash = $jc(_$hash, isConnecting.hashCode);
    _$hash = $jc(_$hash, errorMessage.hashCode);
    _$hash = $jc(_$hash, isEcgGenerating.hashCode);
    _$hash = $jc(_$hash, webViewController.hashCode);
    _$hash = $jc(_$hash, measurementsModel.hashCode);
    _$hash = $jc(_$hash, rawEcgData.hashCode);
    _$hash = $jc(_$hash, ecgImage.hashCode);
    _$hash = $jc(_$hash, isDeviceConnected.hashCode);
    _$hash = $jc(_$hash, isDeviceDataStreaming.hashCode);
    _$hash = $jc(_$hash, deviceId.hashCode);
    _$hash = $jc(_$hash, showDeviceIdError.hashCode);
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
          ..add('isEcgGenerating', isEcgGenerating)
          ..add('webViewController', webViewController)
          ..add('measurementsModel', measurementsModel)
          ..add('rawEcgData', rawEcgData)
          ..add('ecgImage', ecgImage)
          ..add('isDeviceConnected', isDeviceConnected)
          ..add('isDeviceDataStreaming', isDeviceDataStreaming)
          ..add('deviceId', deviceId)
          ..add('showDeviceIdError', showDeviceIdError))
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

  WebViewController? _webViewController;
  WebViewController? get webViewController => _$this._webViewController;
  set webViewController(WebViewController? webViewController) =>
      _$this._webViewController = webViewController;

  List<MeasurementsModel>? _measurementsModel;
  List<MeasurementsModel>? get measurementsModel => _$this._measurementsModel;
  set measurementsModel(List<MeasurementsModel>? measurementsModel) =>
      _$this._measurementsModel = measurementsModel;

  String? _rawEcgData;
  String? get rawEcgData => _$this._rawEcgData;
  set rawEcgData(String? rawEcgData) => _$this._rawEcgData = rawEcgData;

  String? _ecgImage;
  String? get ecgImage => _$this._ecgImage;
  set ecgImage(String? ecgImage) => _$this._ecgImage = ecgImage;

  bool? _isDeviceConnected;
  bool? get isDeviceConnected => _$this._isDeviceConnected;
  set isDeviceConnected(bool? isDeviceConnected) =>
      _$this._isDeviceConnected = isDeviceConnected;

  bool? _isDeviceDataStreaming;
  bool? get isDeviceDataStreaming => _$this._isDeviceDataStreaming;
  set isDeviceDataStreaming(bool? isDeviceDataStreaming) =>
      _$this._isDeviceDataStreaming = isDeviceDataStreaming;

  String? _deviceId;
  String? get deviceId => _$this._deviceId;
  set deviceId(String? deviceId) => _$this._deviceId = deviceId;

  bool? _showDeviceIdError;
  bool? get showDeviceIdError => _$this._showDeviceIdError;
  set showDeviceIdError(bool? showDeviceIdError) =>
      _$this._showDeviceIdError = showDeviceIdError;

  ECGCaptureDataBuilder();

  ECGCaptureDataBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _state = $v.state;
      _isConnected = $v.isConnected;
      _isConnecting = $v.isConnecting;
      _errorMessage = $v.errorMessage;
      _isEcgGenerating = $v.isEcgGenerating;
      _webViewController = $v.webViewController;
      _measurementsModel = $v.measurementsModel;
      _rawEcgData = $v.rawEcgData;
      _ecgImage = $v.ecgImage;
      _isDeviceConnected = $v.isDeviceConnected;
      _isDeviceDataStreaming = $v.isDeviceDataStreaming;
      _deviceId = $v.deviceId;
      _showDeviceIdError = $v.showDeviceIdError;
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
          webViewController: webViewController,
          measurementsModel: measurementsModel,
          rawEcgData: rawEcgData,
          ecgImage: ecgImage,
          isDeviceConnected: BuiltValueNullFieldError.checkNotNull(
              isDeviceConnected, r'ECGCaptureData', 'isDeviceConnected'),
          isDeviceDataStreaming: BuiltValueNullFieldError.checkNotNull(
              isDeviceDataStreaming,
              r'ECGCaptureData',
              'isDeviceDataStreaming'),
          deviceId: deviceId,
          showDeviceIdError: BuiltValueNullFieldError.checkNotNull(
              showDeviceIdError, r'ECGCaptureData', 'showDeviceIdError'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
