-- Issue #3: Bestelldetails ohne parsebares orderDate dürfen nicht bei jedem Abruf erneut geladen werden.
-- Run: test/run.sh test/test_missing_order_date_backoff.lua
package.path = "./test/?.lua;" .. package.path
local mm = require("mm_shim")

local env = mm.loadPlugin("amazon-bestellungen.lua")
env.secUsername = "test@example.com"

local INVALID = env.invalidDate or 1e99
local now = os.time()

local function page(inner)
  return mm.HTML('<html><body><div id="orderDetails" class="a-section">' .. inner .. '</div></body></html>')
end

-- Seitenvarianten mit Root-Text, aber ohne parsebares orderDate (Harness issue3).
local variants = {
  missing_component = '<div data-component="orderId">303-9800000-3000000</div><div data-component="purchasedItems">Artikel</div>',
  empty_component   = '<div data-component="orderDate"></div><div data-component="orderId">303-9800000-3000000</div>',
}

for name, inner in pairs(variants) do
  env.connectShopWithCheck = function() return page(inner) end
  local order = {
    orderCode = "303-9800000-3000000",
    detailsDate = 0,
    bookingDate = INVALID,
    detailsUrl = "/your-orders/order-details?orderID=303-9800000-3000000",
  }
  assert(env.getOrderDetails(order) == false,
    name .. ": missing order date must still count as an incomplete details fetch")
  assert(order.detailsParsed ~= true,
    name .. ": missing order date must not be marked as successfully parsed")
  assert(order.bookingDate == INVALID,
    name .. ": missing order date must keep invalidDate as bookingDate")
  assert(type(order.detailsDate) == "number" and order.detailsDate > now,
    name .. ": missing order date must schedule detailsDate into the future, got " .. tostring(order.detailsDate))
  assert(env.orderNeedsDetailsForAccount(order, now + 3600, "test@example.com") == false,
    name .. ": order without date must not be due again on the next refresh")
end

-- List reappearance: incomplete stubs (no positions) must requeue despite a
-- future detailsDate; completed-but-undated entries keep the #3 backoff.
env.LocalStorage = {
  OrderCache = { ["303-9800000-3000000"] = { orderTotal = 1 } },
  refreshSince = now - (3 * 24 * 60 * 60),
}
local futureDetails = now + (7 * 24 * 60 * 60)
assert(env.isIncrementalMoneyMoneyRefresh(env.LocalStorage.refreshSince, now) == true,
  "fixture must be an incremental MoneyMoney refresh")

local incomplete = {
  orderCode = "303-9800000-3000000",
  bookingDate = INVALID,
  detailsDate = futureDetails,
  orderPositions = {},
}
assert(env.scheduleKnownOrderDetailsRefresh(incomplete) == true,
  "incomplete stub without positions must requeue on list reappearance")
assert(incomplete.detailsDate == 1,
  "incomplete stub detailsDate must reset to due")

local undatedComplete = {
  orderCode = "303-9800000-3000002",
  bookingDate = INVALID,
  detailsDate = futureDetails,
  orderPositions = { { purpose = "Item", amount = 1000, qty = 1 } },
}
assert(env.scheduleKnownOrderDetailsRefresh(undatedComplete) == false,
  "completed undated entry must keep missing-date backoff on list reappearance")
assert(undatedComplete.detailsDate == futureDetails,
  "future detailsDate must be preserved for completed undated entries")

local dated = {
  orderCode = "303-9800000-3000001",
  bookingDate = now - (2 * 24 * 60 * 60),
  detailsDate = futureDetails,
  orderPositions = { { purpose = "Item", amount = 1000, qty = 1 } },
}
assert(env.scheduleKnownOrderDetailsRefresh(dated) == true,
  "dated order must still re-queue details for refund/return pickup")
assert(dated.detailsDate == 1,
  "dated order detailsDate must reset to due")

print("missing order date backoff OK")
