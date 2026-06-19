importScripts("https://www.gstatic.com/firebasejs/10.7.1/firebase-app-compat.js");
importScripts("https://www.gstatic.com/firebasejs/10.7.1/firebase-messaging-compat.js");

firebase.initializeApp({
    apiKey: "AIzaSyAkqrOdaJfhPwt1Jd65QLrvsY_rrC_LBC4",
    authDomain: "entre-80c1b.firebaseapp.com",
    projectId: "entre-80c1b",
    storageBucket: "entre-80c1b.firebasestorage.app",
    messagingSenderId: "311711021937",
    appId: "1:311711021937:web:a9a847e147d3772bfdd4d0"
});

const messaging = firebase.messaging();

messaging.onBackgroundMessage((payload) => {
    console.log('[firebase-messaging-sw.js] Received background message ', payload);
    const notificationTitle = payload.notification.title;
    const notificationOptions = {
        body: payload.notification.body,
        icon: '/icons/Icon-192.png'
    };

    self.registration.showNotification(notificationTitle, notificationOptions);
});
