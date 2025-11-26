# 💧 OTB Cobro de Agua – Proyecto Final (Módulo 5 - BaaS)

Aplicación móvil desarrollada en **Flutter** utilizando **Firebase** como Backend-as-a-Service (BaaS).  
Permite gestionar **socios, medidores, lecturas y cobros** para una Organización Territorial de Base (OTB).

---

## 🚀 Tecnologías Utilizadas

- **Flutter 3.x**
- **Firebase Authentication**
- **Firebase Firestore**
- **Firebase Crashlytics**
- **Firebase Storage** (opcional)
- Arquitectura modular basada en pantallas

---

## 📦 Funcionalidades Principales

### 🔐 Autenticación de usuarios
- Inicio de sesión con correo y contraseña  
- Registro automático si el usuario no existe  
- Manejo de errores personalizado  

### 👥 Gestión de Socios
CRUD completo sobre la colección `socios`:
- Crear socio  
- Editar socio  
- Eliminar socio  
- Listar socios  

### 🔢 Gestión de Medidores
Colección `medidores`:
- Crear medidor  
- Asignarlo a un socio  
- Activar/Inactivar  

### 💧 Lecturas y Cobros
Colección `lecturas`:
- Registro de lectura anterior y actual  
- Cálculo automático de consumo en m³  
- Cálculo de monto a pagar  
- Marcar como pagado / pendiente  

### 🧨 Crashlytics
- Crash manual desde `HomeScreen`  
- Registro automático de errores  
- Uso de `recordError()` para errores no fatales  

---

## 📁 Estructura del Proyecto

```
lib/
 ├─ main.dart
 ├─ firebase_options.dart
 ├─ screens/
 │   ├─ login_screen.dart
 │   ├─ home_screen.dart
 │   ├─ socios_screen.dart
 │   ├─ meters_screen.dart
 │   └─ lecturas_screen.dart
```

---

## 🔧 Instalación

1. Clonar el repositorio:
```
git clone https://github.com/raulmatrix/agua_otb_mod5.git
```

2. Instalar dependencias:
```
flutter pub get
```

3. Ejecutar la app:
```
flutter run
```

---

## 🧪 Probar Crashlytics

1. Abrir la app  
2. Ir al Home  
3. Presionar el botón 🐞  
4. La app se cerrará (crash forzado)
5. Revisar en Firebase → Crashlytics  

---

## 📄 Documento Final (incluido en esta entrega)

Se adjunta documento explicativo con:

- Arquitectura  
- Servicios BaaS utilizados  
- Flujos principales  
- Mejoras y limitaciones  
- Evidencia del uso de Crashlytics  

---

## 👨‍💻 Autor

**Raúl Vera Portanda**  
Proyecto final – Módulo 5  
Diplomado en Desarrollo y Programación de Aplicaciones Móviles – Univalle

