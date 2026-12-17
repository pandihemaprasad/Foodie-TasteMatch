<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ page import="java.util.Map"%>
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

/* Handle Clear Cart action server-side without modifying CartServlet */
if ("POST".equalsIgnoreCase(request.getMethod()) && "true".equals(request.getParameter("clearCart"))) {
	if (cart != null && cart.getItems() != null) {
		cart.getItems().clear();
	}
	session.removeAttribute("cart");
	session.removeAttribute("restaurantId");
	response.sendRedirect("Cart.jsp?msg=cleared");
	return;
}

String msgParam = request.getParameter("msg");
String errParam = request.getParameter("err");

boolean hasItems = (cart != null && cart.getItems() != null && !cart.getItems().isEmpty());

if (hasItems && (restaurantId == null || restaurantId <= 0)) {
	for (CartItem firstItem : cart.getItems().values()) {
		restaurantId = firstItem.getRestaurantId();
		break;
	}
}

/* Load Restaurant metadata once (cached in session to avoid repeated DB queries) */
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

/* Server-side price validation & total calculation (never trust JS totals) */
double itemTotal = 0.0;
int totalItemCount = 0;
MenuDAOImp menuDao = null;

if (hasItems) {
	for (CartItem item : cart.getItems().values()) {
		int qty = item.getQuantity();
		if (qty < 1) {
			qty = 1;
		}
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

double discountAmount = 0.0;
double deliveryFee = hasItems ? 40.0 : 0.0;
double gst = hasItems ? (itemTotal * 0.05) : 0.0;
double grandTotal = itemTotal - discountAmount + deliveryFee + gst;
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Your Cart — Foodie</title>
<style>
:root {
	--primary: #E84D36;
	--primary-dark: #cf3d27;
	--bg: #FFFFFF;
	--bg-secondary: #FFF4ED;
	--bg-light: #F7F7F7;
	--text: #252525;
	--text-muted: #666666;
	--border: #EAEAEA;
	--success-bg: #ECFDF3;
	--success-text: #15803D;
	--error-bg: #FEF2F2;
	--error-text: #B91C1C;
	--shadow-sm: 0 4px 14px rgba(37, 37, 37, 0.06);
	--shadow-md: 0 12px 28px rgba(37, 37, 37, 0.11);
	--radius-lg: 20px;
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

/* Sticky Navbar */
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
	padding: 14px 24px;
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

.nav-links {
	display: flex;
	align-items: center;
	gap: 10px;
}

.nav-link {
	padding: 8px 14px;
	border-radius: 10px;
	font-size: 14px;
	font-weight: 600;
	color: var(--text);
	transition: background-color 0.2s ease, color 0.2s ease;
}

.nav-link:hover,
.nav-link.active {
	background: var(--bg-secondary);
	color: var(--primary);
}

/* Main Wrapper */
.page-wrap {
	max-width: 1240px;
	margin: 0 auto;
	padding: 28px 24px 64px;
}

/* Alerts */
.alert {
	display: flex;
	align-items: center;
	justify-content: space-between;
	gap: 12px;
	padding: 14px 18px;
	border-radius: 14px;
	margin-bottom: 20px;
	font-size: 14px;
	font-weight: 600;
}

.alert-success {
	background: var(--success-bg);
	color: var(--success-text);
	border: 1px solid rgba(21, 128, 61, 0.25);
}

.alert-error {
	background: var(--error-bg);
	color: var(--error-text);
	border: 1px solid rgba(185, 28, 28, 0.25);
}

.alert-warn {
	background: var(--bg-secondary);
	color: var(--text);
	border: 1px solid rgba(232, 77, 54, 0.25);
}

.alert-close {
	background: transparent;
	border: none;
	font-size: 18px;
	font-weight: 700;
	cursor: pointer;
	color: inherit;
}

/* Cart Header */
.cart-header-card {
	background: #FFFFFF;
	border: 1px solid var(--border);
	border-radius: var(--radius-lg);
	padding: 22px 24px;
	box-shadow: var(--shadow-sm);
	display: flex;
	align-items: center;
	justify-content: space-between;
	flex-wrap: wrap;
	gap: 16px;
	margin-bottom: 24px;
}

.cart-title-group h1 {
	font-size: 26px;
	font-weight: 800;
	color: var(--text);
}

.cart-subtitle {
	font-size: 14px;
	color: var(--text-muted);
	margin-top: 2px;
}

.header-actions {
	display: flex;
	align-items: center;
	gap: 12px;
	flex-wrap: wrap;
}

.continue-link {
	display: inline-flex;
	align-items: center;
	gap: 6px;
	padding: 10px 16px;
	border-radius: 10px;
	background: var(--bg-secondary);
	color: var(--primary);
	font-size: 14px;
	font-weight: 700;
	transition: background-color 0.2s ease;
}

.continue-link:hover {
	background: #ffe6d6;
}

.clear-cart-btn {
	padding: 10px 16px;
	border-radius: 10px;
	border: 1px solid rgba(185, 28, 28, 0.28);
	background: #FFFFFF;
	color: var(--error-text);
	font-size: 14px;
	font-weight: 700;
	cursor: pointer;
	transition: background-color 0.2s ease;
}

.clear-cart-btn:hover {
	background: var(--error-bg);
}

/* Two-Column Grid */
.cart-layout {
	display: grid;
	grid-template-columns: 1.65fr 1fr;
	gap: 24px;
	align-items: start;
}

/* Restaurant Info Banner inside Cart */
.rest-strip {
	background: var(--bg-secondary);
	border: 1px solid rgba(232, 77, 54, 0.16);
	border-radius: 16px;
	padding: 14px 18px;
	display: flex;
	align-items: center;
	justify-content: space-between;
	flex-wrap: wrap;
	gap: 10px;
	margin-bottom: 16px;
}

.rest-strip-name {
	font-size: 16px;
	font-weight: 800;
	color: var(--text);
}

.rest-strip-meta {
	font-size: 13px;
	color: var(--text-muted);
	font-weight: 600;
}

/* Cart Item Cards */
.cart-items-list {
	display: flex;
	flex-direction: column;
	gap: 14px;
}

.cart-item-card {
	background: #FFFFFF;
	border: 1px solid var(--border);
	border-radius: 18px;
	padding: 16px;
	box-shadow: var(--shadow-sm);
	display: grid;
	grid-template-columns: 92px 1fr auto;
	gap: 16px;
	align-items: center;
	transition: transform 0.2s ease, box-shadow 0.2s ease;
}

.cart-item-card:hover {
	transform: translateY(-2px);
	box-shadow: var(--shadow-md);
}

.item-thumb {
	width: 92px;
	height: 92px;
	border-radius: 12px;
	overflow: hidden;
	background: var(--bg-light);
}

.item-thumb img {
	width: 100%;
	height: 100%;
	object-fit: cover;
}

.item-details {
	min-width: 0;
}

.item-restaurant-tag {
	font-size: 12px;
	font-weight: 700;
	color: var(--primary);
	margin-bottom: 2px;
}

.item-name {
	font-size: 17px;
	font-weight: 700;
	color: var(--text);
	margin-bottom: 4px;
}

.item-unit-price {
	font-size: 13px;
	color: var(--text-muted);
	font-weight: 600;
}

.item-actions-col {
	display: flex;
	flex-direction: column;
	align-items: flex-end;
	gap: 10px;
}

.item-subtotal {
	font-size: 18px;
	font-weight: 800;
	color: var(--text);
}

.qty-row {
	display: flex;
	align-items: center;
	gap: 10px;
}

.qty-control {
	display: inline-flex;
	align-items: center;
	border: 1.5px solid var(--border);
	border-radius: 10px;
	background: var(--bg-light);
	overflow: hidden;
}

.qty-btn {
	width: 34px;
	height: 34px;
	border: none;
	background: transparent;
	color: var(--text);
	font-size: 17px;
	font-weight: 800;
	cursor: pointer;
	transition: background-color 0.15s ease, color 0.15s ease;
}

.qty-btn:hover:not(:disabled) {
	background: var(--bg-secondary);
	color: var(--primary);
}

.qty-btn:disabled {
	opacity: 0.5;
	cursor: wait;
}

.qty-value {
	min-width: 30px;
	text-align: center;
	font-size: 14px;
	font-weight: 800;
	background: #FFFFFF;
	line-height: 34px;
}

.remove-btn {
	border: none;
	background: transparent;
	color: var(--error-text);
	font-size: 13px;
	font-weight: 700;
	cursor: pointer;
	padding: 4px 8px;
	border-radius: 6px;
}

.remove-btn:hover {
	background: var(--error-bg);
}

/* Order Summary Card */
.summary-card {
	position: sticky;
	top: 86px;
	background: #FFFFFF;
	border: 1px solid var(--border);
	border-radius: var(--radius-lg);
	padding: 24px;
	box-shadow: var(--shadow-sm);
}

.summary-card h2 {
	font-size: 20px;
	font-weight: 800;
	margin-bottom: 18px;
	padding-bottom: 12px;
	border-bottom: 1px solid var(--border);
}

.summary-row {
	display: flex;
	justify-content: space-between;
	align-items: center;
	margin-bottom: 12px;
	font-size: 14px;
	color: var(--text-muted);
	font-weight: 600;
}

.summary-row span:last-child {
	color: var(--text);
	font-weight: 700;
}

.summary-row.discount span:last-child {
	color: var(--success-text);
}

.summary-divider {
	border: none;
	border-top: 2px dashed var(--border);
	margin: 16px 0;
}

.summary-total {
	display: flex;
	justify-content: space-between;
	align-items: center;
	font-size: 20px;
	font-weight: 800;
	color: var(--text);
	margin-bottom: 18px;
}

.summary-total span:last-child {
	color: var(--primary);
}

.checkout-btn {
	display: block;
	width: 100%;
	text-align: center;
	padding: 14px 20px;
	border-radius: 12px;
	background: var(--primary);
	color: #FFFFFF;
	font-size: 16px;
	font-weight: 700;
	box-shadow: 0 6px 16px rgba(232, 77, 54, 0.28);
	transition: background-color 0.2s ease, transform 0.2s ease;
}

.checkout-btn:hover {
	background: var(--primary-dark);
	transform: translateY(-2px);
}

.secondary-btn {
	display: block;
	width: 100%;
	text-align: center;
	margin-top: 10px;
	padding: 12px 18px;
	border-radius: 12px;
	background: var(--bg-secondary);
	color: var(--primary);
	font-size: 14px;
	font-weight: 700;
}

.summary-note {
	margin-top: 14px;
	font-size: 12px;
	color: var(--text-muted);
	text-align: center;
}

/* Empty Cart */
.empty-cart-card {
	background: #FFFFFF;
	border: 1px solid var(--border);
	border-radius: var(--radius-lg);
	padding: 56px 24px;
	text-align: center;
	box-shadow: var(--shadow-sm);
	max-width: 640px;
	margin: 24px auto;
}

.empty-illustration {
	width: 96px;
	height: 96px;
	margin: 0 auto 20px;
	border-radius: 50%;
	background: var(--bg-secondary);
	color: var(--primary);
	display: flex;
	align-items: center;
	justify-content: center;
}

.empty-cart-card h2 {
	font-size: 24px;
	font-weight: 800;
	margin-bottom: 8px;
}

.empty-cart-card p {
	font-size: 14px;
	color: var(--text-muted);
	margin-bottom: 24px;
}

.explore-btn {
	display: inline-block;
	padding: 13px 28px;
	border-radius: 12px;
	background: var(--primary);
	color: #FFFFFF;
	font-size: 15px;
	font-weight: 700;
}

.explore-btn:hover {
	background: var(--primary-dark);
}

/* Responsive */
@media (max-width: 920px) {
	.cart-layout {
		grid-template-columns: 1fr;
	}

	.summary-card {
		position: static;
	}
}

@media (max-width: 600px) {
	.cart-item-card {
		grid-template-columns: 74px 1fr;
	}

	.item-thumb {
		width: 74px;
		height: 74px;
	}

	.item-actions-col {
		grid-column: 1 / -1;
		flex-direction: row;
		justify-content: space-between;
		align-items: center;
		padding-top: 10px;
		border-top: 1px solid var(--bg-light);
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

			<div class="nav-links">
				<a href="RestaurantServlet" class="nav-link">Home</a>
				<a href="Cart.jsp" class="nav-link active">Cart</a>
				<% if (loggedInUser != null) { %>
					<a href="Profile.jsp" class="nav-link">Hi, <%= loggedInUser.getUsername() %></a>
				<% } else { %>
					<a href="login.html" class="nav-link">Login</a>
				<% } %>
			</div>
		</div>
	</nav>

	<main class="page-wrap">

		<!-- Feedback Messages -->
		<% if ("cleared".equals(msgParam)) { %>
			<div class="alert alert-success" id="statusAlert">
				<span>Your cart has been cleared successfully.</span>
				<button type="button" class="alert-close" onclick="this.parentElement.remove()">&times;</button>
			</div>
		<% } else if (errParam != null && !errParam.trim().isEmpty()) { %>
			<div class="alert alert-error" id="statusAlert">
				<span>Could not update cart. Please try again.</span>
				<button type="button" class="alert-close" onclick="this.parentElement.remove()">&times;</button>
			</div>
		<% } %>

		<% if (hasItems && loggedInUser == null) { %>
			<div class="alert alert-warn">
				<span>Please <a href="login.html" style="color:#E84D36; text-decoration:underline;">login</a> before placing your order at checkout.</span>
			</div>
		<% } %>

		<!-- Cart Header -->
		<section class="cart-header-card">
			<div class="cart-title-group">
				<h1>Shopping Cart</h1>
				<p class="cart-subtitle">
					<%= totalItemCount %> <%= totalItemCount == 1 ? "item" : "items" %> in your cart
				</p>
			</div>

			<div class="header-actions">
				<% if (restaurantId != null && restaurantId > 0) { %>
					<a href="menu?restaurantID=<%= restaurantId %>" class="continue-link">&larr; Continue Shopping</a>
				<% } else { %>
					<a href="RestaurantServlet" class="continue-link">&larr; Browse Restaurants</a>
				<% } %>

				<% if (hasItems) { %>
					<form action="Cart.jsp" method="post" id="clearCartForm" style="margin:0;">
						<input type="hidden" name="clearCart" value="true">
						<button type="submit" class="clear-cart-btn">Clear Cart</button>
					</form>
				<% } %>
			</div>
		</section>

		<% if (hasItems) { %>

		<div class="cart-layout">
			<!-- Left: Cart Items -->
			<section>
				<div class="rest-strip">
					<div>
						<div class="rest-strip-name">Ordering from: <%= restaurantName %></div>
						<div class="rest-strip-meta"><%= restaurantAddress %> &bull; Est. <%= restaurantEta %> mins</div>
					</div>
					<a href="menu?restaurantID=<%= restaurantId %>" class="continue-link">+ Add More Items</a>
				</div>

				<div class="cart-items-list" id="cartItemsList">
					<%
					for (CartItem item : cart.getItems().values()) {
						Menu cachedMenu = (Menu) session.getAttribute("cachedMenu_" + item.getMenuId());
						String itemImg = (cachedMenu != null && cachedMenu.getImagePath() != null)
								? cachedMenu.getImagePath() : fallbackImage;
						int qty = Math.max(1, item.getQuantity());
						double lineSubtotal = item.getPrice() * qty;
					%>
					<article class="cart-item-card">
						<div class="item-thumb">
							<img src="<%= request.getContextPath() %>/<%= itemImg %>"
							     alt="<%= item.getName() %>"
							     loading="lazy"
							     decoding="async">
						</div>

						<div class="item-details">
							<div class="item-restaurant-tag"><%= restaurantName %></div>
							<h3 class="item-name"><%= item.getName() %></h3>
							<div class="item-unit-price">Unit Price: &#8377;<%= String.format("%.2f", item.getPrice()) %></div>
						</div>

						<div class="item-actions-col">
							<div class="item-subtotal">&#8377;<%= String.format("%.2f", lineSubtotal) %></div>

							<div class="qty-row">
								<div class="qty-control">
									<form action="CartServlet" method="post" class="cart-action-form" data-confirm="<%= qty <= 1 ? "Remove " + item.getName() + " from cart?" : "" %>">
										<input type="hidden" name="action" value="update">
										<input type="hidden" name="menuId" value="<%= item.getMenuId() %>">
										<input type="hidden" name="restaurantId" value="<%= item.getRestaurantId() %>">
										<input type="hidden" name="quantity" value="<%= qty - 1 %>">
										<button type="submit" class="qty-btn" aria-label="Decrease quantity">&minus;</button>
									</form>

									<span class="qty-value"><%= qty %></span>

									<form action="CartServlet" method="post" class="cart-action-form" data-maxcheck="<%= qty >= 20 ? "true" : "false" %>">
										<input type="hidden" name="action" value="update">
										<input type="hidden" name="menuId" value="<%= item.getMenuId() %>">
										<input type="hidden" name="restaurantId" value="<%= item.getRestaurantId() %>">
										<input type="hidden" name="quantity" value="<%= qty + 1 %>">
										<button type="submit" class="qty-btn" <%= qty >= 20 ? "disabled" : "" %> aria-label="Increase quantity">+</button>
									</form>
								</div>

								<form action="CartServlet" method="post" class="cart-action-form" data-confirm="Are you sure you want to remove <%= item.getName() %>?">
									<input type="hidden" name="action" value="delete">
									<input type="hidden" name="menuId" value="<%= item.getMenuId() %>">
									<input type="hidden" name="restaurantId" value="<%= item.getRestaurantId() %>">
									<button type="submit" class="remove-btn">Remove</button>
								</form>
							</div>
						</div>
					</article>
					<% } %>
				</div>
			</section>

			<!-- Right: Order Summary -->
			<aside class="summary-card">
				<h2>Order Summary</h2>

				<div class="summary-row">
					<span>Subtotal (<%= totalItemCount %> <%= totalItemCount == 1 ? "item" : "items" %>)</span>
					<span>&#8377;<%= String.format("%.2f", itemTotal) %></span>
				</div>

				<% if (discountAmount > 0) { %>
				<div class="summary-row discount">
					<span>Discount</span>
					<span>-&nbsp;&#8377;<%= String.format("%.2f", discountAmount) %></span>
				</div>
				<% } %>

				<div class="summary-row">
					<span>Delivery Charges</span>
					<span>&#8377;<%= String.format("%.2f", deliveryFee) %></span>
				</div>

				<div class="summary-row">
					<span>Taxes &amp; GST (5%)</span>
					<span>&#8377;<%= String.format("%.2f", gst) %></span>
				</div>

				<hr class="summary-divider">

				<div class="summary-total">
					<span>Grand Total</span>
					<span>&#8377;<%= String.format("%.2f", grandTotal) %></span>
				</div>

				<a href="Checkout.jsp" class="checkout-btn">Proceed to Checkout</a>
				<a href="menu?restaurantID=<%= restaurantId %>" class="secondary-btn">Add More Items</a>

				<p class="summary-note">
					All item prices are verified directly with our menu database on the server.
				</p>
			</aside>
		</div>

		<% } else { %>

		<!-- Empty Cart State -->
		<section class="empty-cart-card">
			<div class="empty-illustration" aria-hidden="true">
				<svg width="44" height="44" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round">
					<circle cx="9" cy="21" r="1"/>
					<circle cx="20" cy="21" r="1"/>
					<path d="M1 1h4l2.68 13.39a2 2 0 0 0 2 1.61h9.72a2 2 0 0 0 2-1.61L23 6H6"/>
				</svg>
			</div>
			<h2>Your Cart is Empty</h2>
			<p>Looks like you haven't added any dishes yet. Explore top restaurants near you to get started.</p>
			<a href="RestaurantServlet" class="explore-btn">Explore Restaurants</a>
		</section>

		<% } %>

	</main>

	<script>
	(function() {
		const clearForm = document.getElementById("clearCartForm");
		if (clearForm) {
			clearForm.addEventListener("submit", function(e) {
				if (!confirm("Are you sure you want to clear all items from your cart?")) {
					e.preventDefault();
				}
			});
		}

		const itemsList = document.getElementById("cartItemsList");
		if (itemsList) {
			itemsList.addEventListener("submit", function(e) {
				const form = e.target.closest(".cart-action-form");
				if (!form) return;

				const maxCheck = form.getAttribute("data-maxcheck");
				if (maxCheck === "true") {
					e.preventDefault();
					return;
				}

				const confirmMsg = form.getAttribute("data-confirm");
				if (confirmMsg && confirmMsg.trim().length > 0) {
					if (!confirm(confirmMsg)) {
						e.preventDefault();
						return;
					}
				}

				const btn = form.querySelector("button[type='submit']");
				if (btn) {
					if (btn.dataset.submitted === "1") {
						e.preventDefault();
						return;
					}
					btn.dataset.submitted = "1";
					btn.disabled = true;
				}
			});
		}
	})();
	</script>

</body>
</html>