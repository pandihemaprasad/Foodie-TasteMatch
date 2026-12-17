<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ page import="com.food.Model.Cart"%>
<%@ page import="com.food.Model.CartItem"%>
<%@ page import="com.food.Model.Menu"%>
<%@ page import="com.food.Model.Restaurant"%>
<%@ page import="com.food.Model.User"%>
<%@ page import="com.food.DAOImp.MenuDAOImp"%>
<%@ page import="com.food.DAOImp.RestaurantDAOImp"%>

<%
Cart cart = (Cart) session.getAttribute("cart");
Integer restaurantId = (Integer) session.getAttribute("restaurantId");
User loggedInUser = (User) session.getAttribute("user");

boolean hasItems = (cart != null && cart.getItems() != null && !cart.getItems().isEmpty());

if (hasItems && (restaurantId == null || restaurantId <= 0)) {
	for (CartItem firstItem : cart.getItems().values()) {
		restaurantId = firstItem.getRestaurantId();
		break;
	}
}

/* Load restaurant metadata (cached in session) */
Restaurant cartRestaurant = null;
if (hasItems && restaurantId != null && restaurantId > 0) {
	String restCacheKey = "cachedRestaurant_" + restaurantId;
	cartRestaurant = (Restaurant) session.getAttribute(restCacheKey);
	if (cartRestaurant == null) {
		try {
			RestaurantDAOImp rDao = new RestaurantDAOImp();
			cartRestaurant = rDao.getRestaurant(restaurantId);
			if (cartRestaurant != null) {
				session.setAttribute(restCacheKey, cartRestaurant);
			}
		} catch (Exception ignored) {}
	}
}

String restaurantName = (cartRestaurant != null && cartRestaurant.getRestaurantName() != null)
		? cartRestaurant.getRestaurantName() : "Selected Restaurant";
String restaurantAddress = (cartRestaurant != null && cartRestaurant.getAddress() != null)
		? cartRestaurant.getAddress() : "Bangalore";
int restaurantEta = (cartRestaurant != null) ? cartRestaurant.getDeliveryTime() : 30;
String fallbackImage = (cartRestaurant != null && cartRestaurant.getImagePath() != null)
		? cartRestaurant.getImagePath() : "Images/paradise.jpg";

/* Server-side price validation & total calculation */
double itemTotal = 0.0;
int totalItemCount = 0;
MenuDAOImp menuDao = null;

if (hasItems) {
	for (CartItem item : cart.getItems().values()) {
		int qty = Math.max(1, item.getQuantity());
		String menuCacheKey = "cachedMenu_" + item.getMenuId();
		Menu dbMenu = (Menu) session.getAttribute(menuCacheKey);
		if (dbMenu == null) {
			try {
				if (menuDao == null) {
					menuDao = new MenuDAOImp();
				}
				dbMenu = menuDao.getMenu(item.getMenuId());
				if (dbMenu != null) {
					session.setAttribute(menuCacheKey, dbMenu);
				}
			} catch (Exception ignored) {}
		}
		if (dbMenu != null && dbMenu.getPrice() > 0) {
			item.setPrice(dbMenu.getPrice());
		}
		itemTotal += item.getPrice() * qty;
		totalItemCount += qty;
	}
}

double delivery = hasItems ? 40.0 : 0.0;
double gst = hasItems ? (itemTotal * 0.05) : 0.0;
double grand = itemTotal + delivery + gst;
String prefillName = (loggedInUser != null && loggedInUser.getUsername() != null)
		? loggedInUser.getUsername() : "";
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Secure Checkout — Foodie</title>
<style>
:root {
	--primary: #E84D36;
	--primary-dark: #cf3d27;
	--bg: #FFFFFF;
	--bg-secondary: #FFF4ED;
	--bg-light: #F7F7F7;
	--text: #252525;
	--text-muted: #666666;
	--border: #E8E8E8;
	--success-bg: #ECFDF3;
	--success-text: #15803D;
	--shadow-sm: 0 6px 18px rgba(37, 37, 37, 0.06);
	--shadow-lg: 0 18px 45px rgba(37, 37, 37, 0.13);
	--radius-lg: 22px;
}

* {
	margin: 0;
	padding: 0;
	box-sizing: border-box;
	font-family: 'Segoe UI', -apple-system, BlinkMacSystemFont, Roboto, sans-serif;
}

body {
	background: var(--bg-light);
	color: var(--text);
	line-height: 1.5;
	min-height: 100vh;
}

a {
	text-decoration: none;
	color: inherit;
}

/* Sticky Navbar with Checkout Progress */
.navbar {
	position: sticky;
	top: 0;
	z-index: 1000;
	background: rgba(255, 255, 255, 0.96);
	backdrop-filter: blur(10px);
	border-bottom: 1px solid var(--border);
}

.nav-inner {
	max-width: 1240px;
	margin: 0 auto;
	padding: 13px 24px;
	display: flex;
	align-items: center;
	justify-content: space-between;
	gap: 16px;
}

.logo {
	display: inline-flex;
	align-items: center;
	gap: 9px;
	font-size: 24px;
	font-weight: 800;
	color: var(--primary);
}

.logo-badge {
	width: 36px;
	height: 36px;
	border-radius: 10px;
	background: var(--primary);
	color: #FFFFFF;
	display: inline-flex;
	align-items: center;
	justify-content: center;
}

.steps-bar {
	display: flex;
	align-items: center;
	gap: 10px;
	font-size: 13px;
	font-weight: 700;
	color: var(--text-muted);
}

.step-pill {
	display: inline-flex;
	align-items: center;
	gap: 6px;
	padding: 6px 12px;
	border-radius: 999px;
	background: var(--bg-light);
}

.step-pill.done {
	background: var(--success-bg);
	color: var(--success-text);
}

.step-pill.active {
	background: var(--bg-secondary);
	color: var(--primary);
	border: 1px solid rgba(232, 77, 54, 0.25);
}

.nav-links {
	display: flex;
	align-items: center;
	gap: 8px;
}

.nav-link {
	padding: 8px 14px;
	border-radius: 10px;
	font-size: 14px;
	font-weight: 600;
	transition: background-color 0.2s ease, color 0.2s ease;
}

.nav-link:hover {
	background: var(--bg-secondary);
	color: var(--primary);
}

/* Premium Food Hero Header */
.checkout-hero {
	position: relative;
	background:
		linear-gradient(110deg, rgba(20, 20, 20, 0.88) 0%, rgba(37, 37, 37, 0.72) 55%, rgba(232, 77, 54, 0.52) 100%),
		url("https://images.unsplash.com/photo-1504674900247-0877df9cc836?auto=format&fit=crop&w=1600&q=80");
	background-size: cover;
	background-position: center;
	padding: 46px 24px 86px;
	color: #FFFFFF;
}

.hero-inner {
	max-width: 1240px;
	margin: 0 auto;
	display: flex;
	align-items: flex-end;
	justify-content: space-between;
	flex-wrap: wrap;
	gap: 18px;
}

.hero-eyebrow {
	display: inline-flex;
	align-items: center;
	gap: 7px;
	background: rgba(255, 244, 237, 0.16);
	border: 1px solid rgba(255, 255, 255, 0.26);
	padding: 5px 14px;
	border-radius: 999px;
	font-size: 12px;
	font-weight: 700;
	letter-spacing: 0.4px;
	margin-bottom: 12px;
}

.hero-inner h1 {
	font-size: clamp(28px, 4vw, 40px);
	font-weight: 800;
	letter-spacing: -0.6px;
	margin-bottom: 6px;
}

.hero-inner p {
	font-size: 15px;
	color: rgba(255, 255, 255, 0.88);
}

.hero-total-chip {
	background: rgba(255, 255, 255, 0.14);
	backdrop-filter: blur(10px);
	border: 1px solid rgba(255, 255, 255, 0.24);
	border-radius: 16px;
	padding: 14px 22px;
	text-align: right;
}

.hero-total-chip span {
	display: block;
	font-size: 12px;
	color: rgba(255, 255, 255, 0.82);
	font-weight: 600;
}

.hero-total-chip strong {
	font-size: 24px;
	font-weight: 800;
	color: #FFFFFF;
}

/* Main Overlapping Checkout Layout */
.checkout-main {
	max-width: 1240px;
	margin: -48px auto 0;
	padding: 0 24px 56px;
	position: relative;
	z-index: 2;
}

.login-warning {
	background: var(--bg-secondary);
	border: 1px solid rgba(232, 77, 54, 0.35);
	border-radius: 16px;
	padding: 16px 20px;
	margin-bottom: 20px;
	display: flex;
	align-items: center;
	justify-content: space-between;
	flex-wrap: wrap;
	gap: 12px;
	box-shadow: var(--shadow-sm);
}

.login-warning-text {
	font-size: 14px;
	font-weight: 700;
	color: var(--text);
}

.login-cta {
	background: var(--primary);
	color: #FFFFFF;
	padding: 9px 18px;
	border-radius: 10px;
	font-size: 13px;
	font-weight: 700;
}

.checkout-grid {
	display: grid;
	grid-template-columns: 1.25fr 0.95fr;
	gap: 26px;
	align-items: start;
}

.panel-card {
	background: #FFFFFF;
	border: 1px solid var(--border);
	border-radius: var(--radius-lg);
	padding: 28px;
	box-shadow: var(--shadow-lg);
}

.panel-title {
	display: flex;
	align-items: center;
	gap: 10px;
	font-size: 21px;
	font-weight: 800;
	color: var(--text);
	margin-bottom: 6px;
}

.panel-title svg {
	color: var(--primary);
}

.panel-sub {
	font-size: 13px;
	color: var(--text-muted);
	margin-bottom: 22px;
}

.form-row-2 {
	display: grid;
	grid-template-columns: 1fr 1fr;
	gap: 16px;
}

.input-group {
	margin-bottom: 18px;
}

.input-group label {
	display: block;
	font-size: 13px;
	font-weight: 700;
	color: var(--text);
	margin-bottom: 7px;
}

.input-wrap {
	position: relative;
}

.input-icon {
	position: absolute;
	left: 14px;
	top: 14px;
	color: var(--text-muted);
	pointer-events: none;
}

.input-wrap input,
.input-wrap textarea {
	width: 100%;
	padding: 13px 14px 13px 42px;
	border: 1.5px solid var(--border);
	border-radius: 12px;
	background: var(--bg-light);
	font-size: 14px;
	color: var(--text);
	transition: border-color 0.2s ease, background-color 0.2s ease, box-shadow 0.2s ease;
}

.input-wrap textarea {
	min-height: 105px;
	resize: vertical;
}

.input-wrap input:focus,
.input-wrap textarea:focus {
	outline: none;
	background: #FFFFFF;
	border-color: var(--primary);
	box-shadow: 0 0 0 4px rgba(232, 77, 54, 0.14);
}

/* Payment Selector Cards */
.payment-section {
	margin-top: 8px;
	margin-bottom: 24px;
}

.payment-section h3 {
	font-size: 16px;
	font-weight: 800;
	margin-bottom: 12px;
}

.payment-grid {
	display: grid;
	grid-template-columns: repeat(3, 1fr);
	gap: 12px;
}

.payment-card {
	position: relative;
	display: flex;
	flex-direction: column;
	gap: 6px;
	padding: 15px 14px;
	border-radius: 14px;
	border: 1.5px solid var(--border);
	background: var(--bg-light);
	cursor: pointer;
	transition: all 0.2s ease;
}

.payment-card:hover {
	border-color: var(--primary);
	background: var(--bg-secondary);
}

.payment-card input[type="radio"] {
	position: absolute;
	opacity: 0;
	pointer-events: none;
}

.payment-card.selected {
	border-color: var(--primary);
	background: var(--bg-secondary);
	box-shadow: 0 6px 16px rgba(232, 77, 54, 0.14);
}

.pay-top {
	display: flex;
	align-items: center;
	justify-content: space-between;
	font-size: 14px;
	font-weight: 800;
	color: var(--text);
}

.pay-dot {
	width: 16px;
	height: 16px;
	border-radius: 50%;
	border: 2px solid #BDBDBD;
	display: inline-flex;
	align-items: center;
	justify-content: center;
}

.payment-card.selected .pay-dot {
	border-color: var(--primary);
}

.payment-card.selected .pay-dot::after {
	content: "";
	width: 8px;
	height: 8px;
	border-radius: 50%;
	background: var(--primary);
}

.pay-sub {
	font-size: 12px;
	color: var(--text-muted);
}

.place-order-btn {
	width: 100%;
	padding: 16px 22px;
	border: none;
	border-radius: 14px;
	background: var(--primary);
	color: #FFFFFF;
	font-size: 17px;
	font-weight: 800;
	cursor: pointer;
	box-shadow: 0 10px 24px rgba(232, 77, 54, 0.32);
	transition: background-color 0.2s ease, transform 0.2s ease;
}

.place-order-btn:hover:not(:disabled) {
	background: var(--primary-dark);
	transform: translateY(-2px);
}

.place-order-btn:disabled {
	opacity: 0.65;
	cursor: not-allowed;
}

/* Right Summary Column */
.summary-sticky {
	position: sticky;
	top: 84px;
}

.rest-header-pill {
	background: var(--bg-secondary);
	border: 1px solid rgba(232, 77, 54, 0.18);
	border-radius: 14px;
	padding: 12px 15px;
	margin-bottom: 18px;
	display: flex;
	align-items: center;
	justify-content: space-between;
	gap: 10px;
}

.rest-header-pill strong {
	display: block;
	font-size: 15px;
	color: var(--text);
}

.rest-header-pill span {
	font-size: 12px;
	color: var(--text-muted);
	font-weight: 600;
}

.summary-items {
	max-height: 290px;
	overflow-y: auto;
	margin-bottom: 16px;
	padding-right: 4px;
}

.summary-item {
	display: flex;
	align-items: center;
	gap: 12px;
	padding: 11px 0;
	border-bottom: 1px solid var(--bg-light);
}

.summary-item img {
	width: 52px;
	height: 52px;
	border-radius: 10px;
	object-fit: cover;
	flex-shrink: 0;
	background: var(--bg-light);
}

.summary-item-info {
	flex: 1;
	min-width: 0;
}

.summary-item-info h4 {
	font-size: 14px;
	font-weight: 700;
	color: var(--text);
	white-space: nowrap;
	overflow: hidden;
	text-overflow: ellipsis;
}

.summary-item-info p {
	font-size: 12px;
	color: var(--text-muted);
}

.summary-item-price {
	font-size: 14px;
	font-weight: 800;
	color: var(--text);
}

.bill-row {
	display: flex;
	justify-content: space-between;
	align-items: center;
	font-size: 14px;
	color: var(--text-muted);
	font-weight: 600;
	margin-bottom: 10px;
}

.bill-row span:last-child {
	color: var(--text);
	font-weight: 700;
}

.bill-divider {
	border: none;
	border-top: 2px dashed var(--border);
	margin: 14px 0;
}

.bill-total {
	display: flex;
	justify-content: space-between;
	align-items: center;
	font-size: 20px;
	font-weight: 800;
	color: var(--text);
	margin-bottom: 18px;
}

.bill-total span:last-child {
	color: var(--primary);
}

.trust-grid {
	display: grid;
	grid-template-columns: 1fr 1fr;
	gap: 10px;
}

.trust-box {
	background: var(--bg-light);
	border-radius: 12px;
	padding: 11px 12px;
	font-size: 12px;
	font-weight: 600;
	color: var(--text);
	display: flex;
	align-items: center;
	gap: 8px;
}

.trust-box svg {
	color: var(--primary);
	flex-shrink: 0;
}

.secure-badge {
	margin-top: 14px;
	background: var(--success-bg);
	color: var(--success-text);
	border-radius: 12px;
	padding: 11px 14px;
	text-align: center;
	font-size: 13px;
	font-weight: 700;
}

/* Empty Cart Checkout Guard */
.empty-checkout {
	background: #FFFFFF;
	border-radius: var(--radius-lg);
	padding: 54px 24px;
	text-align: center;
	box-shadow: var(--shadow-lg);
	max-width: 600px;
	margin: 0 auto;
}

.empty-checkout h2 {
	font-size: 24px;
	font-weight: 800;
	margin-bottom: 8px;
}

.empty-checkout p {
	font-size: 14px;
	color: var(--text-muted);
	margin-bottom: 22px;
}

.explore-btn {
	display: inline-block;
	padding: 13px 26px;
	border-radius: 12px;
	background: var(--primary);
	color: #FFFFFF;
	font-weight: 700;
}

.footer {
	text-align: center;
	padding: 24px 16px 36px;
	font-size: 13px;
	color: var(--text-muted);
}

@media (max-width: 920px) {
	.checkout-grid {
		grid-template-columns: 1fr;
	}

	.summary-sticky {
		position: static;
	}

	.steps-bar {
		display: none;
	}
}

@media (max-width: 620px) {
	.form-row-2,
	.payment-grid,
	.trust-grid {
		grid-template-columns: 1fr;
	}

	.checkout-hero {
		padding: 32px 16px 72px;
	}

	.checkout-main {
		padding: 0 16px 40px;
	}

	.panel-card {
		padding: 20px;
	}
}
</style>
</head>
<body>

	<!-- Sticky Navbar -->
	<nav class="navbar">
		<div class="nav-inner">
			<a href="RestaurantServlet" class="logo">
				<span class="logo-badge" aria-hidden="true">
					<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round">
						<path d="M3 2v7c0 1.1.9 2 2 2h4a2 2 0 0 0 2-2V2"/>
						<path d="M7 2v20"/>
						<path d="M21 15V2v0a5 5 0 0 0-5 5v6c0 1.1.9 2 2 2h3Zm0 0v7"/>
					</svg>
				</span>
				<span>Foodie</span>
			</a>

			<div class="steps-bar">
				<span class="step-pill done">1. Cart</span>
				<span>&rarr;</span>
				<span class="step-pill active">2. Checkout</span>
				<span>&rarr;</span>
				<span class="step-pill">3. Confirmed</span>
			</div>

			<div class="nav-links">
				<a href="RestaurantServlet" class="nav-link">Home</a>
				<a href="Cart.jsp" class="nav-link">Cart</a>
			</div>
		</div>
	</nav>

	<!-- Premium Food Hero Banner -->
	<header class="checkout-hero">
		<div class="hero-inner">
			<div>
				<span class="hero-eyebrow">Fast &amp; Secure Foodie Checkout</span>
				<h1>Almost There! Complete Your Order</h1>
				<p>
					<% if (hasItems) { %>
						Ordering from <strong><%= restaurantName %></strong> &bull; Estimated delivery in <%= restaurantEta %> mins
					<% } else { %>
						Review your delivery details and complete your order securely
					<% } %>
				</p>
			</div>

			<% if (hasItems) { %>
			<div class="hero-total-chip">
				<span>Payable Amount (<%= totalItemCount %> <%= totalItemCount == 1 ? "item" : "items" %>)</span>
				<strong>&#8377;<%= String.format("%.2f", grand) %></strong>
			</div>
			<% } %>
		</div>
	</header>

	<main class="checkout-main">

		<% if (hasItems) { %>

			<% if (loggedInUser == null) { %>
			<div class="login-warning">
				<span class="login-warning-text">
					You are not logged in yet. Please login first so your order links to your Foodie account.
				</span>
				<a href="login.html" class="login-cta">Login to Continue</a>
			</div>
			<% } %>

			<div class="checkout-grid">
				<!-- Left Column: Delivery & Payment -->
				<section class="panel-card">
					<h2 class="panel-title">
						<svg width="20" height="20" viewBox="0 0 24 24" fill="currentColor">
							<path d="M12 2C8.13 2 5 5.13 5 9c0 5.25 7 13 7 13s7-7.75 7-13c0-3.87-3.13-7-7-7zm0 9.5a2.5 2.5 0 1 1 0-5 2.5 2.5 0 0 1 0 5z"/>
						</svg>
						Delivery &amp; Payment Details
					</h2>
					<p class="panel-sub">Enter accurate delivery details for smooth doorstep handoff</p>

					<form action="OrderServlet" method="post" id="checkoutForm">
						<div class="form-row-2">
							<div class="input-group">
								<label for="fullname">Full Name</label>
								<div class="input-wrap">
									<svg class="input-icon" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.1">
										<path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"/>
										<circle cx="12" cy="7" r="4"/>
									</svg>
									<input type="text" id="fullname" name="fullname" value="<%= prefillName %>" placeholder="Enter full name" required>
								</div>
							</div>

							<div class="input-group">
								<label for="mobile">Mobile Number</label>
								<div class="input-wrap">
									<svg class="input-icon" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.1">
										<path d="M22 16.92v3a2 2 0 0 1-2.18 2 19.79 19.79 0 0 1-8.63-3.07 19.5 19.5 0 0 1-6-6 19.79 19.79 0 0 1-3.07-8.67A2 2 0 0 1 4.11 2h3a2 2 0 0 1 2 1.72c.127.96.361 1.903.7 2.81a2 2 0 0 1-.45 2.11L8.09 9.91a16 16 0 0 0 6 6l1.27-1.27a2 2 0 0 1 2.11-.45c.907.339 1.85.573 2.81.7A2 2 0 0 1 22 16.92z"/>
									</svg>
									<input type="tel" id="mobile" name="mobile" placeholder="10-digit mobile number" pattern="[0-9]{10}" maxlength="10" title="Enter a valid 10-digit mobile number" required>
								</div>
							</div>
						</div>

						<div class="input-group">
							<label for="address">Delivery Address</label>
							<div class="input-wrap">
								<svg class="input-icon" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.1">
									<path d="M3 9l9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"/>
									<polyline points="9 22 9 12 15 12 15 22"/>
								</svg>
								<textarea id="address" name="address" placeholder="House/Flat No., Street, Landmark, City" required></textarea>
							</div>
						</div>

						<div class="payment-section">
							<h3>Select Payment Method</h3>
							<div class="payment-grid" id="paymentGrid">
								<label class="payment-card selected">
									<input type="radio" name="payment" value="UPI" checked required>
									<span class="pay-top">
										<span>UPI</span>
										<span class="pay-dot"></span>
									</span>
									<span class="pay-sub">GPay, PhonePe, Paytm</span>
								</label>

								<label class="payment-card">
									<input type="radio" name="payment" value="CARD">
									<span class="pay-top">
										<span>Card</span>
										<span class="pay-dot"></span>
									</span>
									<span class="pay-sub">Credit or Debit Card</span>
								</label>

								<label class="payment-card">
									<input type="radio" name="payment" value="COD">
									<span class="pay-top">
										<span>Cash on Delivery</span>
										<span class="pay-dot"></span>
									</span>
									<span class="pay-sub">Pay when order arrives</span>
								</label>
							</div>
						</div>

						<button type="submit" class="place-order-btn" id="placeOrderBtn" <%= loggedInUser == null ? "disabled" : "" %>>
							<%= loggedInUser == null ? "Login Required to Place Order" : ("Place Order &bull; &#8377;" + String.format("%.2f", grand)) %>
						</button>
					</form>
				</section>

				<!-- Right Column: Sticky Order Summary -->
				<aside class="panel-card summary-sticky">
					<h2 class="panel-title">
						<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2">
							<path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/>
							<polyline points="14 2 14 8 20 8"/>
							<line x1="16" y1="13" x2="8" y2="13"/>
							<line x1="16" y1="17" x2="8" y2="17"/>
						</svg>
						Order Summary
					</h2>
					<p class="panel-sub"><%= totalItemCount %> <%= totalItemCount == 1 ? "item" : "items" %> ready for preparation</p>

					<div class="rest-header-pill">
						<div>
							<strong><%= restaurantName %></strong>
							<span><%= restaurantAddress %> &bull; Est. <%= restaurantEta %> mins</span>
						</div>
						<a href="Cart.jsp" style="font-size:12px; font-weight:700; color:#E84D36;">Edit Cart</a>
					</div>

					<div class="summary-items">
						<%
						for (CartItem item : cart.getItems().values()) {
							Menu cachedMenu = (Menu) session.getAttribute("cachedMenu_" + item.getMenuId());
							String itemImg = (cachedMenu != null && cachedMenu.getImagePath() != null)
									? cachedMenu.getImagePath() : fallbackImage;
							int qty = Math.max(1, item.getQuantity());
						%>
						<div class="summary-item">
							<img src="<%= request.getContextPath() %>/<%= itemImg %>" alt="<%= item.getName() %>" loading="lazy">
							<div class="summary-item-info">
								<h4><%= item.getName() %></h4>
								<p>Qty: <%= qty %> &times; &#8377;<%= String.format("%.2f", item.getPrice()) %></p>
							</div>
							<span class="summary-item-price">&#8377;<%= String.format("%.2f", item.getPrice() * qty) %></span>
						</div>
						<% } %>
					</div>

					<div class="bill-row">
						<span>Items Total</span>
						<span>&#8377;<%= String.format("%.2f", itemTotal) %></span>
					</div>
					<div class="bill-row">
						<span>Delivery Fee</span>
						<span>&#8377;<%= String.format("%.2f", delivery) %></span>
					</div>
					<div class="bill-row">
						<span>GST (5%)</span>
						<span>&#8377;<%= String.format("%.2f", gst) %></span>
					</div>

					<hr class="bill-divider">

					<div class="bill-total">
						<span>Grand Total</span>
						<span>&#8377;<%= String.format("%.2f", grand) %></span>
					</div>

					<div class="trust-grid">
						<div class="trust-box">
							<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2">
								<circle cx="12" cy="12" r="10"/>
								<polyline points="12 6 12 12 16 14"/>
							</svg>
							<span><%= restaurantEta %> Mins Est.</span>
						</div>
						<div class="trust-box">
							<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2">
								<path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/>
							</svg>
							<span>Safe Packaging</span>
						</div>
					</div>

					<div class="secure-badge">
						100% Secure Checkout &bull; Contactless Delivery Available
					</div>
				</aside>
			</div>

		<% } else { %>

			<section class="empty-checkout">
				<h2>Your Cart is Empty</h2>
				<p>Add delicious items from a restaurant menu before proceeding to checkout.</p>
				<a href="RestaurantServlet" class="explore-btn">Explore Restaurants</a>
			</section>

		<% } %>

	</main>

	<footer class="footer">
		Foodie Delivery App &bull; Fast Delivery &bull; Fresh Food &bull; Happy Customers
	</footer>

	<script>
	(function() {
		const paymentGrid = document.getElementById("paymentGrid");
		if (paymentGrid) {
			const cards = paymentGrid.querySelectorAll(".payment-card");
			paymentGrid.addEventListener("change", function(e) {
				if (e.target.name === "payment") {
					cards.forEach(function(c) { c.classList.remove("selected"); });
					e.target.closest(".payment-card").classList.add("selected");
				}
			});
		}

		const checkoutForm = document.getElementById("checkoutForm");
		const placeBtn = document.getElementById("placeOrderBtn");
		if (checkoutForm && placeBtn) {
			checkoutForm.addEventListener("submit", function() {
				if (placeBtn.disabled) return;
				placeBtn.disabled = true;
				placeBtn.textContent = "Placing Order...";
			});
		}
	})();
	</script>

</body>
</html>