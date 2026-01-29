package com.example.flutter_express_ecg_desktop_app;


import com.artem.artemecgdevice.ArtemDeviceHelper;
import com.artem.artemecgdevice.helper.bluetoothUtils.BluetoothConnectionCallBack;
import com.artem.artemecgdevice.helper.bluetoothUtils.BluetoothConnectionError;
import com.artem.artemecgdevice.helper.ecg.ArtemEcgUpdates;
import com.artem.artemecgdevice.helper.ecg.ArtemUsbDeviceUpdates;
import com.artem.artemecgdevice.helper.ecg.GraphHelper;
import com.artem.artemecgdevice.helper.enumeration.ArtemUsbDeviceStatus;
import com.artem.artemecgdevice.helper.enumeration.ConnectionStatus;
import com.artem.artemecgdevice.helper.enumeration.EcgCommand;
import com.artem.artemecgdevice.helper.interpretation.InterpretationResult;
import com.artem.artemecgdevice.helper.visualiser.ArtemVisualiserConstants;

import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.util.Log;
import androidx.annotation.NonNull;

import io.flutter.embedding.android.FlutterActivity;
import io.flutter.embedding.engine.FlutterEngine;
import io.flutter.plugin.common.BinaryMessenger;

public class MainActivity extends FlutterActivity implements EcgDeviceApi.EcgDeviceHostApi, ArtemEcgUpdates, ArtemUsbDeviceUpdates, BluetoothConnectionCallBack {
    private static final String TAG = "MainActivity";
    private EcgDeviceApi.EcgDeviceFlutterApi flutterApi;
    private Handler mainHandler = new Handler(Looper.getMainLooper());



    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);

        ArtemDeviceHelper.initialize(getApplicationContext());
        ArtemDeviceHelper.getInstance().getEcgUsb().setArtemEcgUpdatesCallback(this);
        ArtemDeviceHelper.getInstance().getEcgUsb().setArtemUsbDeviceUpdatesCallback(this);
        ArtemDeviceHelper.getInstance().getEcgBluetooth().setArtemEcgUpdatesCallback(this);
        ArtemDeviceHelper.getInstance().getEcgBluetooth().setArtemBluetoothDeviceUpdatesCallback(this);
    }

    @Override
    public void configureFlutterEngine(@NonNull FlutterEngine flutterEngine) {
        super.configureFlutterEngine(flutterEngine);

        BinaryMessenger messenger = flutterEngine.getDartExecutor().getBinaryMessenger();

        // Create Flutter API for callbacks
        flutterApi = new EcgDeviceApi.EcgDeviceFlutterApi(messenger);

        // Setup Host API
        EcgDeviceApi.EcgDeviceHostApi.setUp(messenger, this);

    }




    @Override
    public void connectDeviceBluetooth() {
        MainActivity.this.runOnUiThread(() -> ArtemDeviceHelper.getInstance().getEcgBluetooth().connectDevice());
    }

    @Override
    public void disconnectDeviceBluetooth() {
        ArtemDeviceHelper.getInstance().getEcgBluetooth().disconnectDevice();

    }

    @Override
    public void startDevice(@NonNull EcgDeviceApi.DeviceCommunicationType type) {
            switch (type){
                case USB:
                    MainActivity.this.runOnUiThread(() ->  ArtemDeviceHelper.getInstance().getEcgUsb().startDevice());
                    break;
                case BLUETOOTH:
                    ArtemDeviceHelper.getInstance().getEcgBluetooth().sendEcgCommand(EcgCommand.startECG);
                    break;
            }
    }

    @Override
    public void stopDevice(@NonNull EcgDeviceApi.DeviceCommunicationType type) {
        switch (type){
            case USB:
                MainActivity.this.runOnUiThread(() ->  ArtemDeviceHelper.getInstance().getEcgUsb().stopDevice());
                break;
            case BLUETOOTH:
                ArtemDeviceHelper.getInstance().getEcgBluetooth().sendEcgCommand(EcgCommand.stopECG);
                break;
        }
    }

    @NonNull
    @Override
    public String getHTMLFileName(@NonNull EcgDeviceApi.WaveFormType type) {
        String fileName="";
        switch (type){
            case PLOTTING_ECG:
                fileName=ArtemVisualiserConstants.plottingHTMLFile;
                break;
            case GENERATE_ECG:
                fileName=ArtemVisualiserConstants.generateGraphHTMLFile;
                break;
        }
        return fileName;
    }


    @Override
    public void startGeneratingEcgGraph(@NonNull EcgDeviceApi.DeviceCommunicationType type) {
        switch (type){
            case USB:
                ArtemDeviceHelper.getInstance().getEcgUsb().startCollectingData();
                break;
            case BLUETOOTH:
                ArtemDeviceHelper.getInstance().getEcgBluetooth().startCollectingData();
                break;
        }
    }

    @Override
    public void reset(@NonNull EcgDeviceApi.DeviceCommunicationType type) {
        switch (type){
            case USB:
                ArtemDeviceHelper.getInstance().getEcgUsb().reset();
                break;
            case BLUETOOTH:
                ArtemDeviceHelper.getInstance().getEcgBluetooth().reset();
                break;
        }
    }

    @NonNull
    @Override
    public Boolean isDeviceConnected(@NonNull EcgDeviceApi.DeviceCommunicationType type) {
        boolean isConnected = false;
        switch (type){
            case USB:
                isConnected=  ArtemDeviceHelper.getInstance().getEcgUsb().getUsbConnectionStatus() == ConnectionStatus.CONNECTED;
                break;
            case BLUETOOTH:
                isConnected =   ArtemDeviceHelper.getInstance().getEcgBluetooth().getConnectionStatus() == ConnectionStatus.CONNECTED;
                break;
        }
        return isConnected;
    }

    @NonNull
    @Override
    public String base64ToImage(@NonNull String base64) {
        return GraphHelper.mergeWithGraph(base64, getApplicationContext());
    }

    @NonNull
    @Override
    public String getJavaScriptFunctionName(@NonNull EcgDeviceApi.WaveFormType type, @NonNull String ecgSamples) {
        String jsFunctionName = "";
        switch (type){
            case PLOTTING_ECG:
                jsFunctionName =  ArtemVisualiserConstants.plottingEcgJSFlutter(ecgSamples);
                break;
            case GENERATE_ECG:
                jsFunctionName =  ArtemVisualiserConstants.generateEcgImageJSFlutter(ecgSamples);
                break;
        }
        return jsFunctionName;
    }


    @NonNull
    @Override
    public String getLibraryVersion() {
        return ArtemDeviceHelper.getInstance().getLibraryVersion();
    }

    @Override
    public void setCallBack(@NonNull EcgDeviceApi.DeviceCommunicationType type) {
        reset(type);
        switch (type){
            case BLUETOOTH:
                ArtemDeviceHelper.getInstance().getEcgBluetooth().setArtemEcgUpdatesCallback(MainActivity.this);
                break;
            case USB:
                ArtemDeviceHelper.getInstance().getEcgUsb().setArtemEcgUpdatesCallback(MainActivity.this);
                break;

        }
    }

    @Override
    public void startGeneratingEcgStrip(@NonNull String rawEcgData, @NonNull String separator) {
        MainActivity.this.runOnUiThread(() -> ArtemDeviceHelper.getInstance().getEcgUsb().startGeneratingEcgStrip(rawEcgData, separator));
    }


    //===================================




    @Override
    protected void onDestroy() {
        super.onDestroy();
     
    }
    //=================================

    @Override
    public void onConnectionSuccessFul() {
        Log.e(TAG, "onConnectionSuccessFul Native");
        onBluetoothDeviceEventCallBack(EcgDeviceApi.BluetoothDeviceEvent.CONNECTION_SUCCESSFUL);
    }

    @Override
    public void onConnectionFail(BluetoothConnectionError bluetoothConnectionError) {
        switch (bluetoothConnectionError) {
            case bluetoothIsNotEnable:
                onBluetoothDeviceEventCallBack(EcgDeviceApi.BluetoothDeviceEvent.BLUETOOTH_NOT_ENABLED);
                break;
            case permissionNotGranted:
                onBluetoothDeviceEventCallBack(EcgDeviceApi.BluetoothDeviceEvent.NEARBY_DEVICES_PERMISSION_NOT_GRANTED);
                break;
            case other:
                onBluetoothDeviceEventCallBack(EcgDeviceApi.BluetoothDeviceEvent.OTHER_ERROR);
                break;
            default:
        }

    }

    @Override
    public void onConnectionLost() {
        onBluetoothDeviceEventCallBack(EcgDeviceApi.BluetoothDeviceEvent.CONNECTION_LOST);
    }

    @Override
    public void onStartCaptureECG() {
        onBluetoothDeviceEventCallBack(EcgDeviceApi.BluetoothDeviceEvent.START_PLOTTING);
    }

    @Override
    public void onStopCaptureECG() {
        onBluetoothDeviceEventCallBack(EcgDeviceApi.BluetoothDeviceEvent.STOP_PLOTTING);
    }


    @Override
    public void onEcgGraphGenerated(String s, String s1) {

    }

    @Override
    public void onEcgStripGraphGenerated(String base64PngImage, String base64GraphImage) {
        mainHandler.post(() -> {
            flutterApi.onEcgStripGraphGenerated(base64GraphImage, new EcgDeviceApi.VoidResult() {
                @Override
                public void success() {}
                @Override
                public void error(@NonNull Throwable error) {
                    Log.e(TAG, "Error calling Flutter API", error);
                }
            });
        });
    }

    @Override
    public void onRecordedRawEcgData(String recordedRawEcgData) {
        mainHandler.post(() -> {
            flutterApi.onRecordedRawEcgData(recordedRawEcgData, new EcgDeviceApi.VoidResult() {
                @Override
                public void success() {}
                @Override
                public void error(@NonNull Throwable error) {
                    Log.e(TAG, "Error calling Flutter API", error);
                }
            });
        });
    }

    @Override
    public void onMeasurementData(InterpretationResult interpretationResult) {
        mainHandler.post(() -> {

            flutterApi.onMeasurementData(interpretationResult.jsonString(), new EcgDeviceApi.VoidResult() {
                @Override
                public void success() {}
                @Override
                public void error(@NonNull Throwable error) {
                    Log.e(TAG, "Error calling Flutter API", error);
                }
            });
        });
    }

   

    @Override
    public void onGenerateEcgDataAvailable(String ecgSamples) {
        mainHandler.post(() -> {
            flutterApi.onGenerateEcgDataAvailable(ecgSamples, new EcgDeviceApi.VoidResult() {
                @Override
                public void success() {}
                @Override
                public void error(@NonNull Throwable error) {
                    Log.e(TAG, "Error calling Flutter API", error);
                }
            });
        });
    }
    
     @Override
    public void onNewPlottingDataAvailable(String s) {
//        Log.e(TAG, "onNewPlottingDataAvailable : \n "+s);

        mainHandler.post(() -> {
                flutterApi.onPlottingDataAvailable(s, new EcgDeviceApi.VoidResult() {
                     @Override
                        public void success() {}
                    @Override
                        public void error(@NonNull Throwable error) {
                        Log.e(TAG, "Error calling Flutter API", error);
                     }
                });
             });
    
    }

    @Override
    public void onUsbStatusChangeEvent(ArtemUsbDeviceStatus status) {
        Log.e(TAG, "onUsbStatusChangeEvent : \n "+status.toString());
        switch (status) {
            case ACTION_USB_DEVICE_ATTACHED:
                onUsbStatusChangeEventCallBack(EcgDeviceApi.ArtemUsbDeviceStatus.ACTION_USB_DEVICE_ATTACHED);
                break;
            case ACTION_USB_DEVICE_DETACHED:
                onUsbStatusChangeEventCallBack(EcgDeviceApi.ArtemUsbDeviceStatus.ACTION_USB_DEVICE_DETACHED);
                break;
            case SERIAL_PORT_CONNECTED:
                onUsbStatusChangeEventCallBack(EcgDeviceApi.ArtemUsbDeviceStatus.SERIAL_PORT_CONNECTED);
                break;
            case SERIAL_PORT_CLOSED:
                onUsbStatusChangeEventCallBack(EcgDeviceApi.ArtemUsbDeviceStatus.SERIAL_PORT_CLOSED);
                break;
            case SERIAL_PORT_UNKNOWN:
                onUsbStatusChangeEventCallBack(EcgDeviceApi.ArtemUsbDeviceStatus.SERIAL_PORT_UNKNOWN);
                break;
            default:
        }
    }
    public void onUsbStatusChangeEventCallBack(EcgDeviceApi.ArtemUsbDeviceStatus value){
        mainHandler.post(() -> {
            flutterApi.onUsbStatusChangeEvent(value, new EcgDeviceApi.VoidResult() {
                @Override
                public void success() {}
                @Override
                public void error(@NonNull Throwable error) {
                    Log.e(TAG, "Error calling Flutter API", error);
                }
            });
        });
    }

    public void onBluetoothDeviceEventCallBack(EcgDeviceApi.BluetoothDeviceEvent value){
        mainHandler.post(() -> {
            flutterApi.onBluetoothDeviceEvent(value, new EcgDeviceApi.VoidResult() {
                @Override
                public void success() {}
                @Override
                public void error(@NonNull Throwable error) {
                    Log.e(TAG, "Error calling Flutter API", error);
                }
            });
        });
    }
}