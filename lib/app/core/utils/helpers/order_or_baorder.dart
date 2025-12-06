import 'dart:developer';

String getOrderType(String idzoId, {Function? order, Function? baOrder}) {
  log("table ${idzoId.substring(0, 2)}");
  if (idzoId.substring(0, 2) == "IZ") {
    if (order != null) {
      order();
    }
    return "order";
  } else {
    if (baOrder != null) {
      baOrder();
    }
    return "baorder";
  }
}
