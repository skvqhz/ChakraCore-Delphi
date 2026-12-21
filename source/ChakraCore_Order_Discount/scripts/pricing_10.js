// All prices are integer cents. Change only this file, then calculate again.
var DISCOUNT_PERCENT = 10;
var THRESHOLD_CENTS = 500000; // 5000.00
var MAX_TOTAL_CENTS = 1000000000000;

function calculateOrder(order) {
    function positiveInteger(value, field, maximum) {
        if (typeof value !== "number" || !isFinite(value) || Math.floor(value) !== value || value <= 0)
            throw new TypeError(field + ": требуется положительное целое число");
        if (value > maximum)
            throw new RangeError(field + ": превышено ограничение примера");
    }
    if (!order || typeof order !== "object" || Array.isArray(order))
        throw new TypeError("Заказ должен быть объектом");
    if (typeof order.orderId !== "string" || !order.orderId.trim())
        throw new TypeError("Не указан номер заказа");
    if (order.customer !== undefined && typeof order.customer !== "string")
        throw new TypeError("Имя покупателя должно быть строкой");
    if (!Array.isArray(order.items) || order.items.length === 0)
        throw new TypeError("Заказ должен содержать хотя бы одну позицию");
    if (order.items.length > 10000)
        throw new RangeError("В примере допускается не более 10000 позиций");
    if (typeof DISCOUNT_PERCENT !== "number" || !isFinite(DISCOUNT_PERCENT) ||
        Math.floor(DISCOUNT_PERCENT) !== DISCOUNT_PERCENT || DISCOUNT_PERCENT < 0 || DISCOUNT_PERCENT > 100)
        throw new TypeError("Скидка должна быть целым числом от 0 до 100");
    positiveInteger(THRESHOLD_CENTS, "Порог скидки", MAX_TOTAL_CENTS);

    var gross = 0, quantity = 0;
    order.items.forEach(function (item, index) {
        if (!item || typeof item !== "object" || Array.isArray(item))
            throw new TypeError("Позиция " + (index + 1) + ": требуется объект");
        if (typeof item.name !== "string" || !item.name.trim())
            throw new TypeError("Позиция " + (index + 1) + ": не указано название");
        positiveInteger(item.priceCents, "Цена", MAX_TOTAL_CENTS);
        positiveInteger(item.quantity, "Количество", 1000000);
        var lineTotal = item.priceCents * item.quantity;
        if (lineTotal > MAX_TOTAL_CENTS || gross > MAX_TOTAL_CENTS - lineTotal)
            throw new RangeError("Общая сумма превышает ограничение примера");
        gross += lineTotal;
        quantity += item.quantity;
    });
    var rate = gross >= THRESHOLD_CENTS ? DISCOUNT_PERCENT : 0;
    var total = Math.round(gross * (100 - rate) / 100);
    return {
        orderId: order.orderId,
        customer: order.customer === undefined ? "" : order.customer,
        grossCents: gross,
        discountPercent: rate,
        discountCents: gross - total,
        totalCents: total,
        linesCount: order.items.length,
        quantityTotal: quantity
    };
}
