// index.js

const functions = require('firebase-functions');
const admin = require('firebase-admin');

// تأكد من تهيئة Firebase Admin SDK
if (!admin.apps.length) {
    admin.initializeApp();
}
const db = admin.firestore();

// -------------------------------------------------------------
// 🌟 الدالة 1: حساب الإيرادات الشهرية
// -------------------------------------------------------------

exports.calculateMonthlyRevenue = functions.https.onCall(async (data, context) => {

    // 1. التحقق الأمني: يجب أن يكون المستخدم مصادقاً (logged in)
    if (!context.auth) {
        throw new functions.https.HttpsError(
            'unauthenticated',
            'يجب تسجيل الدخول لعرض إحصائيات المبيعات.'
        );
    }

    // 2. تحديد نطاق التاريخ (الشهر الحالي)
    const now = new Date();
    const startOfMonth = new Date(now.getFullYear(), now.getMonth(), 1);
    const startOfNextMonth = new Date(now.getFullYear(), now.getMonth() + 1, 1);

    try {
        const snapshot = await db.collection('sales_orders')
            // الفلترة: جلب الطلبات التي حدثت من بداية الشهر الحالي
            .where('orderDate', '>=', startOfMonth)
            .where('orderDate', '<', startOfNextMonth)
            .get();

        let totalRevenue = 0;

        // 3. التجميع (الحساب)
        snapshot.forEach(doc => {
            const orderData = doc.data();
            // يجب التأكد من وجود الحقل وقيمته رقمية
            if (typeof orderData.totalAmount === 'number') {
                totalRevenue += orderData.totalAmount;
            }
        });

        // 4. إرجاع النتيجة
        return {
            revenue: totalRevenue.toFixed(2), // نرجع القيمة كرقم عشري
            message: "تم حساب الإيرادات بنجاح.",
        };

    } catch (error) {
        console.error("خطأ في حساب الإيرادات:", error);
        throw new functions.https.HttpsError(
            'internal',
            'حدث خطأ في السيرفر أثناء معالجة البيانات.'
        );
    }
});