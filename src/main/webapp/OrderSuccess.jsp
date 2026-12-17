<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ page import="java.util.List"%>
<%@ page import="java.util.ArrayList"%>
<%@ page import="com.food.Model.User"%>
<%@ page import="com.food.Model.Order"%>
<%@ page import="com.food.Model.OrderItem"%>
<%@ page import="com.food.Model.Menu"%>
<%@ page import="com.food.Model.Restaurant"%>
<%@ page import="com.food.DAOImp.OrderDAOImp"%>
<%@ page import="com.food.DAOImp.MenuDAOImp"%>
<%@ page import="com.food.DAOImp.RestaurantDAOImp"%>

<%
User loggedInUser = (User) session.getAttribute("user");

Order latestOrder = null;
List<OrderItem> orderItems = new ArrayList<>();
Restaurant orderRestaurant = null;

if (loggedInUser != null) {
	try {
		OrderDAOImp orderDao = new OrderDAOImp();
		List<Order> allOrders = orderDao.getAllOrders(); /* Ordered by orderId DESC */
		if (allOrders != null) {
			for (Order o : allOrders) {
				if (o.getUserId() == loggedInUser.getUserId()) {
					latestOrder = o;
					break;
				}
			}
		}
		if (latestOrder != null) {
			List<OrderItem> fetchedItems = orderDao.getOrderItems(latestOrder.getOrderId());
			if (fetchedItems != null) {
				orderItems = fetchedItems;
			}
			String restCacheKey = "cachedRestaurant_" + latestOrder.getRestaurantId();
			orderRestaurant = (Restaurant) session.getAttribute(restCacheKey);
			if (orderRestaurant == null && latestOrder.getRestaurantId() > 0) {
				try {
					RestaurantDAOImp rDao = new RestaurantDAOImp();
					orderRestaurant = rDao.getRestaurant(latestOrder.getRestaurantId());
					if (orderRestaurant != null) {
						session.setAttribute(restCacheKey, orderRestaurant);
					}
				} catch (Exception ignored) {}
			}
		}
	} catch (Exception ignored) {}
}

String restaurantName = (orderRestaurant != null && orderRestaurant.getRestaurantName() != null)
		? orderRestaurant.getRestaurantName() : "Foodie Partner Kitchen";
int restaurantEta = (orderRestaurant != null) ? orderRestaurant.getDeliveryTime() : 30;
String fallbackImage = (orderRestaurant != null && orderRestaurant.getImagePath() != null)
		? orderRestaurant.getImagePath() : "Images/paradise.jpg";

MenuDAOImp menuDao = null;
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Order Confirmed — Foodie</title>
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
	--success: #16A34A;
	--success-bg: #ECFDF3;
	--success-text: #15803D;
	--shadow-sm: 0 6px 18px rgba(37, 37, 37, 0.06);
	--shadow-lg: 0 20px 50px rgba(37, 37, 37, 0.14);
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
	max-width: 1200px;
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
	background: var(--success-bg);
	color: var(--success-text);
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
}

.nav-link:hover {
	background: var(--bg-secondary);
	color: var(--primary);
}

/* Confirmation Hero */
.success-hero {
	background:
		linear-gradient(115deg, rgba(20, 20, 20, 0.88) 0%, rgba(37, 37, 37, 0.74) 55%, rgba(22, 163, 74, 0.42) 100%),
		url("https://images.unsplash.com/photo-1504674900247-0877df9cc836?auto=format&fit=crop&w=1600&q=80");
	background-size: cover;
	background-position: center;
	padding: 50px 24px 92px;
	color: #FFFFFF;
	text-align: center;
}

.check-circle {
	width: 78px;
	height: 78px;
	margin: 0 auto 18px;
	border-radius: 50%;
	background: var(--success);
	color: #FFFFFF;
	display: flex;
	align-items: center;
	justify-content: center;
	box-shadow: 0 0 0 12px rgba(22, 163, 74, 0.24);
	animation: popIn 0.55s cubic-bezier(0.175, 0.885, 0.32, 1.275);
}

@keyframes popIn {
	0% {
		opacity: 0;
		transform: scale(0.5);
	}
	100% {
		opacity: 1;
		transform: scale(1);
	}
}

.success-hero h1 {
	font-size: clamp(28px, 4vw, 42px);
	font-weight: 800;
	letter-spacing: -0.6px;
	margin-bottom: 8px;
}

.success-hero p {
	font-size: 16px;
	color: rgba(255, 255, 255, 0.9);
	max-width: 600px;
	margin: 0 auto 18px;
}

.order-id-pill {
	display: inline-flex;
	align-items: center;
	gap: 10px;
	background: rgba(255, 255, 255, 0.16);
	border: 1px solid rgba(255, 255, 255, 0.28);
	backdrop-filter: blur(8px);
	padding: 8px 18px;
	border-radius: 999px;
	font-size: 14px;
	font-weight: 700;
}

/* Main Content */
.main-wrap {
	max-width: 1040px;
	margin: -52px auto 0;
	padding: 0 24px 60px;
	position: relative;
	z-index: 2;
}

.status-card {
	background: #FFFFFF;
	border: 1px solid var(--border);
	border-radius: var(--radius-lg);
	padding: 24px 28px;
	box-shadow: var(--shadow-lg);
	margin-bottom: 24px;
}

.tracker-row {
	display: grid;
	grid-template-columns: repeat(4, 1fr);
	gap: 12px;
	margin-top: 16px;
}

.tracker-step {
	padding: 12px 14px;
	border-radius: 14px;
	background: var(--bg-light);
	border: 1px solid var(--border);
	text-align: center;
	font-size: 13px;
	font-weight: 700;
	color: var(--text-muted);
}

.tracker-step.active {
	background: var(--bg-secondary);
	border-color: var(--primary);
	color: var(--primary);
}

.tracker-step span {
	display: block;
	font-size: 11px;
	font-weight: 600;
	margin-top: 2px;
}

.details-grid {
	display: grid;
	grid-template-columns: 1fr 1.1fr;
	gap: 24px;
	align-items: start;
}

.info-card {
	background: #FFFFFF;
	border: 1px solid var(--border);
	border-radius: var(--radius-lg);
	padding: 24px;
	box-shadow: var(--shadow-sm);
}

.info-card h2 {
	font-size: 19px;
	font-weight: 800;
	color: var(--text);
	margin-bottom: 16px;
	padding-bottom: 10px;
	border-bottom: 1px solid var(--bg-light);
}

.detail-line {
	display: flex;
	justify-content: space-between;
	gap: 12px;
	padding: 9px 0;
	border-bottom: 1px solid var(--bg-light);
	font-size: 14px;
}

.detail-line span:first-child {
	color: var(--text-muted);
	font-weight: 600;
}

.detail-line span:last-child {
	color: var(--text);
	font-weight: 700;
	text-align: right;
}

.order-item-row {
	display: flex;
	align-items: center;
	gap: 12px;
	padding: 10px 0;
	border-bottom: 1px solid var(--bg-light);
}

.order-item-row img {
	width: 50px;
	height: 50px;
	border-radius: 10px;
	object-fit: cover;
	background: var(--bg-light);
}

.order-item-meta {
	flex: 1;
}

.order-item-meta h4 {
	font-size: 14px;
	font-weight: 700;
}

.order-item-meta p {
	font-size: 12px;
	color: var(--text-muted);
}

.order-item-amt {
	font-size: 14px;
	font-weight: 800;
}

.total-banner {
	margin-top: 14px;
	padding: 14px 16px;
	border-radius: 14px;
	background: var(--bg-secondary);
	display: flex;
	justify-content: space-between;
	align-items: center;
	font-size: 17px;
	font-weight: 800;
}

.total-banner span:last-child {
	color: var(--primary);
	font-size: 20px;
}

.cta-row {
	margin-top: 26px;
	display: flex;
	justify-content: center;
	flex-wrap: wrap;
	gap: 14px;
}

.btn-primary {
	padding: 14px 28px;
	border-radius: 12px;
	background: var(--primary);
	color: #FFFFFF;
	font-size: 15px;
	font-weight: 700;
	box-shadow: 0 8px 20px rgba(232, 77, 54, 0.28);
	transition: background-color 0.2s ease, transform 0.2s ease;
}

.btn-primary:hover {
	background: var(--primary-dark);
	transform: translateY(-2px);
}

.btn-secondary {
	padding: 14px 26px;
	border-radius: 12px;
	background: #FFFFFF;
	border: 1.5px solid var(--border);
	color: var(--text);
	font-size: 15px;
	font-weight: 700;
	transition: border-color 0.2s ease, background-color 0.2s ease;
}

.btn-secondary:hover {
	border-color: var(--primary);
	background: var(--bg-secondary);
	color: var(--primary);
}

@media (max-width: 860px) {
	.details-grid {
		grid-template-columns: 1fr;
	}

	.steps-bar {
		display: none;
	}
}

@media (max-width: 600px) {
	.tracker-row {
		grid-template-columns: 1fr 1fr;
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
				<span class="step-pill">1. Cart &#10003;</span>
				<span>&rarr;</span>
				<span class="step-pill">2. Checkout &#10003;</span>
				<span>&rarr;</span>
				<span class="step-pill">3. Confirmed &#10003;</span>
			</div>

			<div class="nav-links">
				<a href="RestaurantServlet" class="nav-link">Home</a>
				<a href="Profile.jsp" class="nav-link">Profile</a>
			</div>
		</div>
	</nav>

	<!-- Hero Banner -->
	<header class="success-hero">
		<div class="check-circle" aria-hidden="true">
			<svg width="38" height="38" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="round" stroke-linejoin="round">
				<polyline points="20 6 9 17 4 12"/>
			</svg>
		</div>

		<h1>Order Placed Successfully!</h1>
		<p>
			Thank you for ordering with Foodie. <%= latestOrder != null ? ("Your meal from " + restaurantName + " is now confirmed.") : "Your delicious meal is on the way." %>
		</p>

		<% if (latestOrder != null) { %>
		<div class="order-id-pill">
			<span>Order #<%= latestOrder.getOrderId() %></span>
			<span>&bull;</span>
			<span>Status: <%= latestOrder.getStatus() %></span>
			<span>&bull;</span>
			<span>Est. <%= restaurantEta %> mins</span>
		</div>
		<% } %>
	</header>

	<main class="main-wrap">

		<!-- Live Status Progress Card -->
		<section class="status-card">
			<div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:10px;">
				<div>
					<h2 style="font-size:19px; font-weight:800;">Order Progress</h2>
					<p style="font-size:13px; color:#666666;">Prepared fresh at <strong><%= restaurantName %></strong></p>
				</div>
				<span style="background:#ECFDF3; color:#15803D; padding:6px 14px; border-radius:999px; font-size:13px; font-weight:700;">
					Estimated Delivery: <%= restaurantEta %> mins
				</span>
			</div>

			<div class="tracker-row">
				<div class="tracker-step active">
					Order Placed
					<span>Confirmed</span>
				</div>
				<div class="tracker-step">
					Preparing Food
					<span>Kitchen</span>
				</div>
				<div class="tracker-step">
					Out for Delivery
					<span>On the way</span>
				</div>
				<div class="tracker-step">
					Delivered
					<span>Doorstep</span>
				</div>
			</div>
		</section>

		<% if (latestOrder != null) { %>
		<div class="details-grid">
			<!-- Delivery Details -->
			<section class="info-card">
				<h2>Delivery Information</h2>
				<div class="detail-line">
					<span>Order ID</span>
					<span>#<%= latestOrder.getOrderId() %></span>
				</div>
				<div class="detail-line">
					<span>Restaurant</span>
					<span><%= restaurantName %></span>
				</div>
				<div class="detail-line">
					<span>Customer Name</span>
					<span><%= latestOrder.getCustomerName() %></span>
				</div>
				<div class="detail-line">
					<span>Mobile</span>
					<span><%= latestOrder.getMobile() %></span>
				</div>
				<div class="detail-line">
					<span>Delivery Address</span>
					<span><%= latestOrder.getAddress() %></span>
				</div>
				<div class="detail-line" style="border-bottom:none;">
					<span>Payment Mode</span>
					<span><%= latestOrder.getPaymentMode() %></span>
				</div>
			</section>

			<!-- Ordered Items -->
			<section class="info-card">
				<h2>Items Ordered</h2>
				<%
				for (OrderItem oi : orderItems) {
					String menuCacheKey = "cachedMenu_" + oi.getMenuId();
					Menu dbMenu = (Menu) session.getAttribute(menuCacheKey);
					if (dbMenu == null) {
						try {
							if (menuDao == null) {
								menuDao = new MenuDAOImp();
							}
							dbMenu = menuDao.getMenu(oi.getMenuId());
							if (dbMenu != null) {
								session.setAttribute(menuCacheKey, dbMenu);
							}
						} catch (Exception ignored) {}
					}
					String dishName = (dbMenu != null && dbMenu.getItemName() != null)
							? dbMenu.getItemName() : ("Menu Item #" + oi.getMenuId());
					String dishImg = (dbMenu != null && dbMenu.getImagePath() != null)
							? dbMenu.getImagePath() : fallbackImage;
				%>
				<div class="order-item-row">
					<img src="<%= request.getContextPath() %>/<%= dishImg %>" alt="<%= dishName %>" loading="lazy">
					<div class="order-item-meta">
						<h4><%= dishName %></h4>
						<p>Qty: <%= oi.getQuantity() %> &times; &#8377;<%= String.format("%.2f", oi.getPrice()) %></p>
					</div>
					<span class="order-item-amt">&#8377;<%= String.format("%.2f", oi.getPrice() * oi.getQuantity()) %></span>
				</div>
				<% } %>

				<div class="total-banner">
					<span>Order Amount Recorded</span>
					<span>&#8377;<%= String.format("%.2f", latestOrder.getTotalAmount()) %></span>
				</div>
			</section>
		</div>
		<% } %>

		<div class="cta-row">
			<a href="RestaurantServlet" class="btn-primary">Order More Food</a>
			<a href="Profile.jsp" class="btn-secondary">View Profile &amp; Orders</a>
		</div>

	</main>

</body>
</html>