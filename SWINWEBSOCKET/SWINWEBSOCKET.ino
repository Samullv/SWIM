#include <WiFi.h>
#include <WebSocketsServer.h>

const char* ssid = "Eva02";
const char* password = "marcelino";

const int WS_SERVER_PORT = 5000;
WebSocketsServer webSocketServer(WS_SERVER_PORT);

void setup() {
  Serial.begin(115200);

  WiFi.begin(ssid, password);
  Serial.print("Conectando ao WiFi");

  while (WiFi.status() != WL_CONNECTED) {
    delay(500);
    Serial.print(".");
  }

  Serial.println("\n");

  IPAddress ip = WiFi.localIP();

  Serial.println("===== WIFI CONECTADO =====");
  Serial.print("IP do ESP32: ");
  Serial.println(ip);

  Serial.print("URL WebSocket do ESP32: ws://");
  Serial.print(ip);
  Serial.print(":");
  Serial.println(WS_SERVER_PORT);
  Serial.println("==========================\n");

  webSocketServer.begin();
  webSocketServer.onEvent(onWebSocketEvent);
}

void loop() {
  webSocketServer.loop();
}

void onWebSocketEvent(uint8_t num, WStype_t type, uint8_t * payload, size_t length) {

  if (type == WStype_TEXT) {

    String msg = "";

    for (size_t i = 0; i < length; i++) {
      msg += (char)payload[i];
    }

    msg.trim();

    Serial.print("Mensagem recebida: ");
    Serial.println(msg);

    if (msg == "DIREITA") {
      Serial.println(">>> COMANDO DIREITA DETECTADO");
      webSocketServer.broadcastTXT("DIREITA");
    }
    else if (msg == "ESQUERDA") {
      Serial.println(">>> COMANDO ESQUERDA DETECTADO");
      webSocketServer.broadcastTXT("ESQUERDA");
    }
  }
}
