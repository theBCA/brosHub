import * as functions from "firebase-functions";
import * as admin from "firebase-admin";

admin.initializeApp();

const db = admin.firestore();
const messaging = admin.messaging();

// ============================================================================
// APPOINTMENT FUNCTIONS
// ============================================================================

/**
 * Triggered when a new appointment is created
 * - Sends confirmation notification to customer
 * - Schedules reminder notifications
 */
export const onAppointmentCreated = functions.firestore
  .document("appointments/{appointmentId}")
  .onCreate(async (snapshot, context) => {
    const appointment = snapshot.data();
    const appointmentId = context.params.appointmentId;

    try {
      // Get customer FCM token
      const customerDoc = await db
        .collection("users")
        .doc(appointment.customerId)
        .get();
      const customerData = customerDoc.data();

      if (!customerData?.fcmToken) {
        console.log("No FCM token for customer:", appointment.customerId);
        return null;
      }

      // Send confirmation notification
      const confirmationMessage: admin.messaging.Message = {
        token: customerData.fcmToken,
        notification: {
          title: "Randevu Onayı",
          body: `${appointment.branchName} şubesinde ${formatDate(
            appointment.dateTime.toDate()
          )} tarihli randevunuz oluşturuldu.`,
        },
        data: {
          type: "appointment_confirmation",
          appointmentId: appointmentId,
        },
        apns: {
          payload: {
            aps: {
              sound: "default",
              badge: 1,
            },
          },
        },
      };

      await messaging.send(confirmationMessage);
      console.log("Confirmation notification sent for appointment:", appointmentId);

      // Send notification to admin topic
      const adminNotification: admin.messaging.Message = {
        topic: "admin",
        notification: {
          title: "Yeni Randevu",
          body: `${appointment.customerName} - ${appointment.branchName} - ${formatDate(
            appointment.dateTime.toDate()
          )}`,
        },
        data: {
          type: "new_appointment",
          appointmentId: appointmentId,
        },
      };

      await messaging.send(adminNotification);
      console.log("Admin notification sent for appointment:", appointmentId);

      return null;
    } catch (error) {
      console.error("Error in onAppointmentCreated:", error);
      return null;
    }
  });

/**
 * Triggered when an appointment is updated
 * - Notifies customer of status changes
 */
export const onAppointmentUpdated = functions.firestore
  .document("appointments/{appointmentId}")
  .onUpdate(async (change, context) => {
    const before = change.before.data();
    const after = change.after.data();
    const appointmentId = context.params.appointmentId;

    // Check if status changed
    if (before.status === after.status) {
      return null;
    }

    try {
      // Get customer FCM token
      const customerDoc = await db
        .collection("users")
        .doc(after.customerId)
        .get();
      const customerData = customerDoc.data();

      if (!customerData?.fcmToken) {
        console.log("No FCM token for customer:", after.customerId);
        return null;
      }

      let title = "";
      let body = "";

      switch (after.status) {
        case "confirmed":
          title = "Randevu Onaylandı ✓";
          body = `${formatDate(after.dateTime.toDate())} tarihli randevunuz onaylandı.`;
          break;
        case "cancelled":
          title = "Randevu İptal Edildi";
          body = `${formatDate(after.dateTime.toDate())} tarihli randevunuz iptal edildi.`;
          break;
        default:
          return null;
      }

      const message: admin.messaging.Message = {
        token: customerData.fcmToken,
        notification: {
          title,
          body,
        },
        data: {
          type: "appointment_status_change",
          appointmentId: appointmentId,
          newStatus: after.status,
        },
        apns: {
          payload: {
            aps: {
              sound: "default",
            },
          },
        },
      };

      await messaging.send(message);
      console.log("Status change notification sent for appointment:", appointmentId);

      return null;
    } catch (error) {
      console.error("Error in onAppointmentUpdated:", error);
      return null;
    }
  });

/**
 * Scheduled function to send appointment reminders
 * Runs every hour to check for upcoming appointments
 */
export const sendAppointmentReminders = functions.pubsub
  .schedule("every 1 hours")
  .onRun(async () => {
    const now = new Date();
    const oneHourFromNow = new Date(now.getTime() + 60 * 60 * 1000);
    const twentyFourHoursFromNow = new Date(now.getTime() + 24 * 60 * 60 * 1000);

    try {
      // Find appointments in the next hour (for 1-hour reminder)
      const oneHourReminders = await db
        .collection("appointments")
        .where("dateTime", ">=", admin.firestore.Timestamp.fromDate(now))
        .where("dateTime", "<=", admin.firestore.Timestamp.fromDate(oneHourFromNow))
        .where("status", "in", ["pending", "confirmed"])
        .get();

      for (const doc of oneHourReminders.docs) {
        const appointment = doc.data();
        await sendReminderNotification(
          appointment,
          doc.id,
          "1 saat sonra",
          "appointment_reminder_1h"
        );
      }

      // Find appointments in 24 hours (for 24-hour reminder)
      const twentyFourHourStart = new Date(twentyFourHoursFromNow.getTime() - 30 * 60 * 1000);
      const twentyFourHourEnd = new Date(twentyFourHoursFromNow.getTime() + 30 * 60 * 1000);

      const twentyFourHourReminders = await db
        .collection("appointments")
        .where("dateTime", ">=", admin.firestore.Timestamp.fromDate(twentyFourHourStart))
        .where("dateTime", "<=", admin.firestore.Timestamp.fromDate(twentyFourHourEnd))
        .where("status", "in", ["pending", "confirmed"])
        .get();

      for (const doc of twentyFourHourReminders.docs) {
        const appointment = doc.data();
        await sendReminderNotification(
          appointment,
          doc.id,
          "yarın",
          "appointment_reminder_24h"
        );
      }

      console.log(
        `Sent ${oneHourReminders.size} 1-hour reminders and ${twentyFourHourReminders.size} 24-hour reminders`
      );

      return null;
    } catch (error) {
      console.error("Error in sendAppointmentReminders:", error);
      return null;
    }
  });

async function sendReminderNotification(
  appointment: FirebaseFirestore.DocumentData,
  appointmentId: string,
  timeText: string,
  type: string
): Promise<void> {
  try {
    const customerDoc = await db
      .collection("users")
      .doc(appointment.customerId)
      .get();
    const customerData = customerDoc.data();

    if (!customerData?.fcmToken) {
      return;
    }

    const message: admin.messaging.Message = {
      token: customerData.fcmToken,
      notification: {
        title: "Randevu Hatırlatması ⏰",
        body: `${timeText} ${appointment.branchName} şubesinde randevunuz var!`,
      },
      data: {
        type,
        appointmentId,
      },
      apns: {
        payload: {
          aps: {
            sound: "default",
            badge: 1,
          },
        },
      },
    };

    await messaging.send(message);
  } catch (error) {
    console.error("Error sending reminder:", error);
  }
}

// ============================================================================
// CHAT FUNCTIONS
// ============================================================================

/**
 * Triggered when a new chat message is created
 * - Sends push notification to recipient
 */
export const onChatMessageCreated = functions.firestore
  .document("chatMessages/{messageId}")
  .onCreate(async (snapshot) => {
    const message = snapshot.data();

    try {
      // Determine recipient based on sender role
      let recipientId: string;
      let isAdmin = false;

      if (message.senderRole === "customer") {
        // Customer sent message, notify all admins
        isAdmin = true;
        const adminMessage: admin.messaging.Message = {
          topic: "admin",
          notification: {
            title: "Yeni Mesaj",
            body: `${message.senderName}: ${message.message.substring(0, 50)}${
              message.message.length > 50 ? "..." : ""
            }`,
          },
          data: {
            type: "chat_message",
            conversationId: message.conversationId,
            senderId: message.senderId,
          },
        };

        await messaging.send(adminMessage);
        console.log("Chat notification sent to admins");
      } else {
        // Admin/staff sent message, notify customer
        recipientId = message.conversationId; // conversationId is the customer's userId

        const customerDoc = await db.collection("users").doc(recipientId).get();
        const customerData = customerDoc.data();

        if (customerData?.fcmToken) {
          const customerMessage: admin.messaging.Message = {
            token: customerData.fcmToken,
            notification: {
              title: "Yeni Mesaj - Kuaför",
              body: message.message.substring(0, 100),
            },
            data: {
              type: "chat_message",
              conversationId: message.conversationId,
            },
            apns: {
              payload: {
                aps: {
                  sound: "default",
                  badge: 1,
                },
              },
            },
          };

          await messaging.send(customerMessage);
          console.log("Chat notification sent to customer:", recipientId);
        }
      }

      return null;
    } catch (error) {
      console.error("Error in onChatMessageCreated:", error);
      return null;
    }
  });

// ============================================================================
// ANNOUNCEMENT FUNCTIONS
// ============================================================================

/**
 * HTTP function to send announcement to all users
 */
export const sendAnnouncement = functions.https.onCall(async (data, context) => {
  // Check if caller is admin
  if (!context.auth) {
    throw new functions.https.HttpsError(
      "unauthenticated",
      "User must be authenticated"
    );
  }

  const userDoc = await db.collection("users").doc(context.auth.uid).get();
  const userData = userDoc.data();

  if (userData?.role !== "admin") {
    throw new functions.https.HttpsError(
      "permission-denied",
      "Only admins can send announcements"
    );
  }

  const { title, message, targetAudience } = data;

  if (!title || !message) {
    throw new functions.https.HttpsError(
      "invalid-argument",
      "Title and message are required"
    );
  }

  try {
    let topic = "announcements";

    switch (targetAudience) {
      case "customers":
        topic = "customers";
        break;
      case "staff":
        topic = "staff";
        break;
      default:
        topic = "announcements";
    }

    const notification: admin.messaging.Message = {
      topic,
      notification: {
        title,
        body: message,
      },
      data: {
        type: "announcement",
      },
      apns: {
        payload: {
          aps: {
            sound: "default",
          },
        },
      },
    };

    await messaging.send(notification);

    return { success: true, message: "Announcement sent successfully" };
  } catch (error) {
    console.error("Error sending announcement:", error);
    throw new functions.https.HttpsError("internal", "Failed to send announcement");
  }
});

// ============================================================================
// UTILITY FUNCTIONS
// ============================================================================

function formatDate(date: Date): string {
  const options: Intl.DateTimeFormatOptions = {
    day: "numeric",
    month: "long",
    hour: "2-digit",
    minute: "2-digit",
  };
  return date.toLocaleDateString("tr-TR", options);
}

/**
 * Cleanup function to delete old appointments (older than 1 year)
 * Runs monthly
 */
export const cleanupOldAppointments = functions.pubsub
  .schedule("0 0 1 * *") // First day of each month at midnight
  .onRun(async () => {
    const oneYearAgo = new Date();
    oneYearAgo.setFullYear(oneYearAgo.getFullYear() - 1);

    try {
      const oldAppointments = await db
        .collection("appointments")
        .where("dateTime", "<", admin.firestore.Timestamp.fromDate(oneYearAgo))
        .get();

      const batch = db.batch();
      let count = 0;

      for (const doc of oldAppointments.docs) {
        batch.delete(doc.ref);
        count++;

        // Firestore batch limit is 500
        if (count === 500) {
          await batch.commit();
          count = 0;
        }
      }

      if (count > 0) {
        await batch.commit();
      }

      console.log(`Cleaned up ${oldAppointments.size} old appointments`);
      return null;
    } catch (error) {
      console.error("Error in cleanupOldAppointments:", error);
      return null;
    }
  });

