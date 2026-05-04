// Firebase SDK (compat 버전) — CDN에서 import
importScripts('https://www.gstatic.com/firebasejs/10.12.0/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/10.12.0/firebase-messaging-compat.js');

// TODO: Firebase 프로젝트 설정값으로 교체
// const firebaseConfig = {
//   apiKey: 'YOUR_API_KEY',
//   authDomain: 'YOUR_AUTH_DOMAIN',
//   projectId: 'YOUR_PROJECT_ID',
//   storageBucket: 'YOUR_STORAGE_BUCKET',
//   messagingSenderId: 'YOUR_SENDER_ID',
//   appId: 'YOUR_APP_ID',
// };
// firebase.initializeApp(firebaseConfig);

// TODO: 백그라운드 메시지 핸들러
// const messaging = firebase.messaging();
// messaging.onBackgroundMessage((payload) => {
//   const title = payload.notification?.title ?? 'APS 알림';
//   const options = {
//     body: payload.notification?.body ?? '',
//     icon: '/icons/Icon-192.png',
//   };
//   return self.registration.showNotification(title, options);
// });
