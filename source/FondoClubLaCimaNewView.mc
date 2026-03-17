import Toybox.WatchUi;
import Toybox.Graphics;
import Toybox.System;
import Toybox.Lang;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.ActivityMonitor;
import Toybox.SensorHistory;
import Toybox.Activity;

class FondoClubLaCimaNewView extends WatchUi.WatchFace {

    // Definición de colores basados en la imagen
    const COLOR_BG = 0x005555;      // Verde azulado oscuro de fondo
    const COLOR_TEXT = 0xFFFFCC;    // Beige claro para texto y datos
    const COLOR_ACCENT = 0xAAFF00;  // Verde lima/amarillo brillante para acentos

    // Variables para recursos (Mapas de bits y fuentes personalizadas)
    // En un proyecto real, cargarías estas imágenes aquí.
    // var backgroundBitmap;
    // var logoBitmap;
    // var fontCustomTime;
    // var fontCustomData;

    function initialize() {
        WatchFace.initialize();
    }

    // Se llama cuando este View es traído al primer plano. Carga los recursos aquí.
    function onLayout(dc as Dc) as Void {
        // Ejemplo de cómo cargarías un mapa de bits de fondo:
        // backgroundBitmap = WatchUi.loadResource(Rez.Drawables.mountain_bg);
        // fontCustomTime = WatchUi.loadResource(Rez.Fonts.custom_time_font);
    }

    // Se llama cuando este View es visible.
    function onShow() as Void {
    }

    // El metodo principal de dibujo. Se actualiza cada minuto (o segundo en modo de alta potencia).
    function onUpdate(dc as Dc) as Void {
        // 1. Limpiar la pantalla con el color de fondo
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        // Obtener las dimensiones de la pantalla (Forerunner 245 es 240x240)
        var width = dc.getWidth();
        var height = dc.getHeight();
        var centerX = width / 2;
        var centerY = height / 2;

        // 2. Dibujar el fondo y los acentos visuales
        
        // Dibujar el color de fondo principal
        dc.setColor(COLOR_BG, COLOR_BG);
        dc.fillRectangle(0, 0, width, height);

        // Dibujar el anillo de acento verde brillante interno
        dc.setColor(COLOR_ACCENT, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(3);
        dc.drawCircle(centerX, centerY, (width / 2) - 5);

        // Dibujar el texto de marca "GARMIN" en la parte inferior
        dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(centerX, height - 20, Graphics.FONT_XTINY, "GARMIN", Graphics.TEXT_JUSTIFY_CENTER);

        // Dibujar el texto del modelo "245 MUSIC" en la parte superior
        dc.drawText(centerX, 10, Graphics.FONT_XTINY, "245 MUSIC", Graphics.TEXT_JUSTIFY_CENTER);


        // 3. Dibujar la HORA (Centro Superior)
        var clockTime = System.getClockTime();
        var timeString = Lang.format("$1$:$2$", [clockTime.hour.format("%02d"), clockTime.min.format("%02d")]);
        
        dc.setColor(COLOR_TEXT, Graphics.COLOR_TRANSPARENT);
        // Usamos una fuente del sistema grande para este ejemplo.
        dc.drawText(centerX, 45, Graphics.FONT_NUMBER_MEDIUM, timeString, Graphics.TEXT_JUSTIFY_CENTER);


        // --- IMPLEMENTACIÓN DE LOS DATOS EXTRA (Tu solicitud principal) ---

        // Configuración para el texto de los datos
        dc.setColor(COLOR_TEXT, Graphics.COLOR_TRANSPARENT);
        var dataFont = Graphics.FONT_TINY; // Fuente pequeña para los datos


        // 4. BATERÍA (Superior Izquierda)
        var battery = System.getSystemStats().battery;
        var batteryString = Lang.format("$1$%", [battery.format("%d")]);
        
        // [Aquí dibujarías el icono de la batería]
        // dc.drawBitmap(35, 55, batteryIconBitmap);
        dc.drawText(60, 65, dataFont, batteryString, Graphics.TEXT_JUSTIFY_RIGHT);


        // 5. BLUETOOTH Y NOTIFICACIONES (Superior Derecha)
        var settings = System.getDeviceSettings();
        
        // [Aquí dibujarías el icono de Bluetooth si está conectado]
        if (settings.phoneConnected) {
            // dc.drawBitmap(width - 50, 55, bluetoothIconBitmap);
            dc.drawText(width - 40, 60, Graphics.FONT_XTINY, "BT", Graphics.TEXT_JUSTIFY_LEFT); // Dummy text
        }

        // [Aquí dibujarías el punto de notificación si hay notificaciones]
        if (settings.notificationCount > 0) {
            dc.setColor(COLOR_ACCENT, COLOR_ACCENT);
            dc.fillCircle(width - 25, 65, 3);
            dc.setColor(COLOR_TEXT, Graphics.COLOR_TRANSPARENT); // Reset color
        }


        // 6. BODY BATTERY (Superior Derecha, debajo de BT)
        // Nota: Body Battery requiere acceder a SensorHistory y puede no estar disponible en todos los FW antiguos.
        if (Toybox has :SensorHistory && SensorHistory has :getBodyBatteryHistory) {
            var bbHistory = SensorHistory.getBodyBatteryHistory({:period => 1, :order => SensorHistory.ORDER_NEWEST_FIRST});
            var bbSample = bbHistory.next();
            if (bbSample != null && bbSample.data != null) {
                var bbString = Lang.format("$1$ BB", [bbSample.data.format("%d")]);
                
                // [Aquí dibujarías el icono de Body Battery]
                // dc.drawBitmap(width - 70, 85, bbIconBitmap);
                dc.drawText(width - 35, 95, dataFont, bbString, Graphics.TEXT_JUSTIFY_RIGHT);
            }
        }


        // 7. PASOS (Inferior Izquierda)
        var info = ActivityMonitor.getInfo();
        var steps = info.steps;
        var stepsString = Lang.format("$1$", [steps.format("%d")]);
        
        // [Aquí dibujarías el icono de las huellas]
        // dc.drawBitmap(centerX - 80, height - 70, stepsIconBitmap);
        dc.drawText(centerX - 50, height - 60, dataFont, stepsString, Graphics.TEXT_JUSTIFY_LEFT);
        dc.drawText(centerX - 50, height - 45, Graphics.FONT_XTINY, "PASOS", Graphics.TEXT_JUSTIFY_LEFT);


        // 8. FRECUENCIA CARDÍACA (Inferior Derecha)
        var heartRate = 0;
        var activityInfo = Activity.getActivityInfo(); // <-- CORRECCIÓN: Usar Activity en lugar de ActivityMonitor

        // Intentar obtener la FC en vivo de la actividad actual
        if (activityInfo != null && activityInfo.currentHeartRate != null) {
            heartRate = activityInfo.currentHeartRate;
        } 
        // Si la FC en vivo no está disponible, obtener el último registro del historial de sensores
        else if (Toybox has :SensorHistory && SensorHistory has :getHeartRateHistory) {
            var hrHistory = SensorHistory.getHeartRateHistory({:period => 1, :order => SensorHistory.ORDER_NEWEST_FIRST});
            var hrSample = hrHistory.next();
            if (hrSample != null && hrSample.data != null) {
                heartRate = hrSample.data;
            }
        }

        var hrString = (heartRate > 0) ? Lang.format("$1$", [heartRate.format("%d")]) : "--";

        // [Aquí dibujarías el icono del corazón]
        // dc.drawBitmap(centerX + 30, height - 70, heartIconBitmap);
        dc.drawText(centerX + 60, height - 60, dataFont, hrString, Graphics.TEXT_JUSTIFY_RIGHT);
        dc.drawText(centerX + 60, height - 45, Graphics.FONT_XTINY, "bpm", Graphics.TEXT_JUSTIFY_RIGHT);


        // 9. LOGOTIPO CENTRAL "LA CIMA"
        // Este es un elemento gráfico complejo. Se recomienda usar un Bitmap.
        // Aquí solo dibujamos el texto para posicionarlo.
        dc.setColor(COLOR_TEXT, Graphics.COLOR_TRANSPARENT);
        
        // [Aquí dibujarías el gráfico central completo (C + Corredor + Texto)]
        // dc.drawBitmap(centerX - 60, centerY - 30, laCimaLogoBitmap);

        // Solo texto de marcador de posición
        dc.drawText(centerX + 15, centerY - 10, Graphics.FONT_MEDIUM, "la cima", Graphics.TEXT_JUSTIFY_LEFT);
        dc.drawText(centerX + 15, centerY + 15, Graphics.FONT_XTINY, "trail running py", Graphics.TEXT_JUSTIFY_LEFT);
    }

    // Se llama cuando el dispositivo entra en modo de suspensión (baja potencia).
    // Desactiva las actualizaciones de alta frecuencia aquí.
    function onHide() as Void {
    }

    // Esta función se llama cuando el View se sale de la pantalla de forma permanente.
    function onExitSleep() as Void {
    }

    // Esta función se llama cuando el View entra en modo de suspensión.
    function onEnterSleep() as Void {
    }
}