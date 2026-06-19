const functions = require("firebase-functions");
const admin = require("firebase-admin");
admin.initializeApp();

exports.sendChatNotification = functions.firestore
    .document("chats/{chatId}/messages/{messageId}")
    .onCreate(async (snapshot, context) => {
        const message = snapshot.data();
        const chatId = context.params.chatId;

        // 1. Get Chat Data to find members
        const chatDoc = await admin.firestore().collection("chats").doc(chatId).get();
        const chatData = chatDoc.data();

        if (!chatData) return console.log("Chat not found");

        // 2. Identify Recipient
        const senderId = message.senderId;
        const recipientId = chatData.donorId === senderId ?
            chatData.recipientId :
            chatData.donorId;

        // 3. Get Recipient's FCM Token
        const userDoc = await admin.firestore().collection("users").doc(recipientId).get();
        const userData = userDoc.data();

        if (!userData || !userData.fcmToken) {
            return console.log("No FCM token for user", recipientId);
        }

        // 4. Construct Notification
        const payload = {
            notification: {
                title: "New Message",
                body: message.type === "image" ? "📷 Image sent" : message.content,
                clickAction: "FLUTTER_NOTIFICATION_CLICK",
            },
            data: {
                chatId: chatId,
                senderId: senderId,
            },
            token: userData.fcmToken,
        };

        // 5. Send
        return admin.messaging().send(payload);
    });
