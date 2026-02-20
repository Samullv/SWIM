#include <WiFi.h>
#include <WebSocketsServer.h>
#include <Wire.h>
#include <MPU6050_light.h>

const char* ssid = "Eva02";
const char* password = "marcelino";

WebSocketsServer webSocket = WebSocketsServer(81);
MPU6050 mpu(Wire);

// --- Pinagem Técnica Final ---
#define SDA_PIN 27
#define SCL_PIN 26
#define BOTAO_MAX 22
#define BOTAO_MIN 23

// --- Variáveis de Controle ---
float gatilhoSuperior = 40.0;
float gatilhoInferior = -10.0;
bool estaCorrendo = false;

volatile bool flagMax = false;
volatile bool flagMin = false;

void IRAM_ATTR handleBtnMax() { flagMax = true; }
void IRAM_ATTR handleBtnMin() { flagMin = true; }

void onWebSocketEvent(uint8_t num, WStype_t type, uint8_t * payload, size_t length) {
    if(type == WStype_CONNECTED) {
        Serial.printf("[%u] Godot conectado!\n", num);
    }
}

void setup() {
    Serial.begin(115200);

    Wire.begin(SDA_PIN, SCL_PIN);
    Wire.setClock(400000);

    byte status = mpu.begin();
    while (status != 0) { 
        Serial.print("Erro MPU: "); Serial.println(status);
        delay(1000); 
        status = mpu.begin(); 
    }
    
    Serial.println("Calibrando offsets... Fique parado.");
    delay(2000);
    mpu.calcOffsets();

    pinMode(BOTAO_MAX, INPUT_PULLUP);
    pinMode(BOTAO_MIN, INPUT_PULLUP);
    attachInterrupt(digitalPinToInterrupt(BOTAO_MAX), handleBtnMax, FALLING);
    attachInterrupt(digitalPinToInterrupt(BOTAO_MIN), handleBtnMin, FALLING);

    WiFi.begin(ssid, password);
    Serial.print("Conectando ao WiFi");
    while (WiFi.status() != WL_CONNECTED) { 
        delay(500); 
        Serial.print("."); 
    }
    
    // --- PRINT DO LINK COMPLETO ---
    Serial.println("\n\n======================================");
    Serial.println("CONEXÃO ESTABELECIDA!");
    Serial.print("COPIE ESTE LINK PARA O GODOT: ");
    Serial.print("ws://");
    Serial.print(WiFi.localIP());
    Serial.println(":81");
    Serial.println("======================================\n");

    webSocket.begin();
    webSocket.onEvent(onWebSocketEvent);
}

void loop() {
    webSocket.loop();
    mpu.update();

    float anguloAtual = mpu.getAngleY();
    static float anguloFiltrado = 0;
    anguloFiltrado = (anguloFiltrado * 0.9) + (anguloAtual * 0.1);

    static unsigned long lastDebounce = 0;

    if (flagMax && (millis() - lastDebounce > 500)) {
        gatilhoSuperior = anguloFiltrado - 5.0; 
        Serial.printf(">>>> NOVO LIMITE MAX: %.2f | LINK: ws://%s:81\n", 
                      gatilhoSuperior, WiFi.localIP().toString().c_str());
        webSocket.broadcastTXT("calibrado_max");
        flagMax = false; 
        lastDebounce = millis();
    }

    if (flagMin && (millis() - lastDebounce > 500)) {
        gatilhoInferior = anguloFiltrado + 5.0; 
        Serial.printf(">>>> NOVO LIMITE MIN: %.2f | LINK: ws://%s:81\n", 
                      gatilhoInferior, WiFi.localIP().toString().c_str());
        webSocket.broadcastTXT("calibrado_min");
        flagMin = false; 
        lastDebounce = millis();
    }

    static unsigned long lastSend = 0;
    if (millis() - lastSend > 150) { 
        if (anguloFiltrado >= gatilhoSuperior && !estaCorrendo) {
            estaCorrendo = true;
            webSocket.broadcastTXT("START_RUN");
            Serial.println(">> ENVIADO: START_RUN");
            lastSend = millis();
        } 
        else if (anguloFiltrado <= gatilhoInferior && estaCorrendo) {
            estaCorrendo = false;
            webSocket.broadcastTXT("STOP_RUN");
            Serial.println(">> ENVIADO: STOP_RUN");
            lastSend = millis();
        }
    }

    static unsigned long tDebug = 0;
    if (millis() - tDebug > 1000) {
        Serial.printf("Y: %.2f | Inf: %.2f | Sup: %.2f | Status: %s\n", 
            anguloFiltrado, gatilhoInferior, gatilhoSuperior, estaCorrendo ? "NADANDO" : "PARADO");
        tDebug = millis();
    }
}