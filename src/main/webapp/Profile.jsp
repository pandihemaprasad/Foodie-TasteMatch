<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ page import="java.util.List"%>
<%@ page import="java.util.ArrayList"%>
<%@ page import="java.text.SimpleDateFormat"%>
<%@ page import="com.food.Model.User"%>
<%@ page import="com.food.Model.Order"%>
<%@ page import="com.food.Model.OrderItem"%>
<%@ page import="com.food.Model.Menu"%>
<%@ page import="com.food.Model.Restaurant"%>
<%@ page import="com.food.Model.Cart"%>
<%@ page import="com.food.Model.CartItem"%>
<%@ page import="com.food.DAOImp.OrderDAOImp"%>
<%@ page import="com.food.DAOImp.MenuDAOImp"%>
<%@ page import="com.food.DAOImp.RestaurantDAOImp"%>

<%
/* Handle Logout inside Profile.jsp without modifying existing Servlets */
if ("POST".equalsIgnoreCase(request.getMethod()) && "logout".equals(request.getParameter("action"))) {
	session.invalidate();
	response.sendRedirect("RestaurantServlet");
	return;
}

User loggedInUser = (User) session.getAttribute("user");

Cart cart = (Cart) session.getAttribute("cart");
int cartCount = 0;
if (cart != null && cart.getItems() != null) {
	for (CartItem ci : cart.getItems().values()) {
		cartCount += ci.getQuantity();
	}
}

List<Order> userOrders = new ArrayList<>();
double totalSpent = 0.0;
OrderDAOImp orderDao = null;
MenuDAOImp menuDao = null;
RestaurantDAOImp restDao = null;

if (loggedInUser != null) {
	try {
		orderDao = new OrderDAOImp();
		List<Order> allOrders = orderDao.getAllOrders();
		if (allOrders != null) {
			for (Order o : allOrders) {
				if (o.getUserId() == loggedInUser.getUserId()) {
					userOrders.add(o);
					totalSpent += o.getTotalAmount();
				}
			}
		}
	} catch (Exception ignored) {}
}

String username = (loggedInUser != null && loggedInUser.getUsername() != null && !loggedInUser.getUsername().isEmpty())
		? loggedInUser.getUsername() : "Foodie Guest";
String userInitial = username.substring(0, 1).toUpperCase();
SimpleDateFormat dateFmt = new SimpleDateFormat("dd MMM yyyy, hh:mm a");
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>My Profile — Foodie</title>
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

.nav-links {
	display: flex;
	align-items: center;
	gap: 10px;
}

.nav-link {
	display: inline-flex;
	align-items: center;
	gap: 6px;
	padding: 8px 14px;
	border-radius: 10px;
	font-size: 14px;
	font-weight: 600;
	transition: background-color 0.2s ease, color 0.2s ease;
}

.nav-link:hover,
.nav-link.active {
	background: var(--bg-secondary);
	color: var(--primary);
}

.cart-badge {
	background: var(--primary);
	color: #FFFFFF;
	font-size: 11px;
	font-weight: 700;
	min-width: 20px;
	height: 20px;
	padding: 0 6px;
	border-radius: 999px;
	display: inline-flex;
	align-items: center;
	justify-content: center;
}

/* Profile Hero Banner */
.profile-hero {
	background:
		linear-gradient(110deg, rgba(20, 20, 20, 0.88) 0%, rgba(37, 37, 37, 0.72) 55%, rgba(232, 77, 54, 0.52) 100%),
		url("https://images.unsplash.com/photo-1504674900247-0877df9cc836?auto=format&fit=crop&w=1600&q=80");
	background-size: cover;
	background-position: center;
	padding: 46px 24px 92px;
	color: #FFFFFF;
}

.hero-inner {
	max-width: 1120px;
	margin: 0 auto;
}

.hero-inner h1 {
	font-size: clamp(26px, 4vw, 38px);
	font-weight: 800;
	margin-bottom: 6px;
}

.hero-inner p {
	font-size: 15px;
	color: rgba(255, 255, 255, 0.88);
}

/* Main Content */
.main-wrap {
	max-width: 1120px;
	margin: -54px auto 0;
	padding: 0 24px 64px;
	position: relative;
	z-index: 2;
}

/* Account Card */
.account-card {
	background: #FFFFFF;
	border: 1px solid var(--border);
	border-radius: var(--radius-lg);
	padding: 26px 28px;
	box-shadow: var(--shadow-lg);
	display: flex;
	align-items: center;
	justify-content: space-between;
	flex-wrap: wrap;
	gap: 20px;
	margin-bottom: 28px;
}

.account-left {
	display: flex;
	align-items: center;
	gap: 18px;
	flex-wrap: wrap;
}

.avatar-circle {
	width: 72px;
	height: 72px;
	border-radius: 20px;
	background: linear-gradient(135deg, #E84D36, #cf3d27);
	color: #FFFFFF;
	font-size: 30px;
	font-weight: 800;
	display: flex;
	align-items: center;
	justify-content: center;
	box-shadow: 0 10px 22px rgba(232, 77, 54, 0.28);
}

.user-meta h2 {
	font-size: 22px;
	font-weight: 800;
	color: var(--text);
	margin-bottom: 3px;
}

.user-meta p {
	font-size: 14px;
	color: var(--text-muted);
	margin-bottom: 8px;
}

.role-pill {
	display: inline-block;
	padding: 4px 12px;
	border-radius: 999px;
	background: var(--bg-secondary);
	color: var(--primary);
	font-size: 12px;
	font-weight: 700;
}

.account-stats {
	display: flex;
	align-items: center;
	gap: 14px;
	flex-wrap: wrap;
}

.stat-box {
	background: var(--bg-light);
	border-radius: 14px;
	padding: 12px 18px;
	text-align: center;
	min-width: 118px;
}

.stat-box strong {
	display: block;
	font-size: 20px;
	font-weight: 800;
	color: var(--primary);
}

.stat-box span {
	font-size: 12px;
	color: var(--text-muted);
	font-weight: 600;
}

.logout-btn {
	padding: 11px 20px;
	border-radius: 12px;
	border: 1.5px solid rgba(232, 77, 54, 0.35);
	background: #FFFFFF;
	color: var(--primary);
	font-size: 14px;
	font-weight: 700;
	cursor: pointer;
	transition: background-color 0.2s ease, color 0.2s ease;
}

.logout-btn:hover {
	background: var(--primary);
	color: #FFFFFF;
}

/* Orders Section */
.section-head {
	display: flex;
	align-items: center;
	justify-content: space-between;
	flex-wrap: wrap;
	gap: 12px;
	margin-bottom: 18px;
}

.section-head h2 {
	font-size: 22px;
	font-weight: 800;
}

.orders-list {
	display: flex;
	flex-direction: column;
	gap: 18px;
}

.order-card {
	background: #FFFFFF;
	border: 1px solid var(--border);
	border-radius: var(--radius-lg);
	padding: 22px 24px;
	box-shadow: var(--shadow-sm);
}

.order-top {
	display: flex;
	align-items: center;
	justify-content: space-between;
	flex-wrap: wrap;
	gap: 12px;
	padding-bottom: 14px;
	border-bottom: 1px solid var(--bg-light);
	margin-bottom: 14px;
}

.order-rest {
	font-size: 18px;
	font-weight: 800;
	color: var(--text);
}

.order-sub {
	font-size: 13px;
	color: var(--text-muted);
	margin-top: 2px;
}

.order-badges {
	display: flex;
	align-items: center;
	gap: 10px;
	flex-wrap: wrap;
}

.status-pill {
	background: var(--success-bg);
	color: var(--success-text);
	font-size: 12px;
	font-weight: 700;
	padding: 5px 12px;
	border-radius: 999px;
}

.pay-pill {
	background: var(--bg-secondary);
	color: var(--primary);
	font-size: 12px;
	font-weight: 700;
	padding: 5px 12px;
	border-radius: 999px;
}

.order-items-grid {
	display: grid;
	grid-template-columns: repeat(auto-fill, minmax(230px, 1fr));
	gap: 12px;
	margin-bottom: 14px;
}

.order-dish {
	display: flex;
	align-items: center;
	gap: 10px;
	padding: 10px;
	border-radius: 12px;
	background: var(--bg-light);
}

.order-dish img {
	width: 46px;
	height: 46px;
	border-radius: 9px;
	object-fit: cover;
}

.order-dish h4 {
	font-size: 13px;
	font-weight: 700;
}

.order-dish p {
	font-size: 12px;
	color: var(--text-muted);
}

.order-bottom {
	display: flex;
	align-items: center;
	justify-content: space-between;
	flex-wrap: wrap;
	gap: 10px;
	padding-top: 12px;
	border-top: 1px dashed var(--border);
	font-size: 13px;
	color: var(--text-muted);
}

.order-total {
	font-size: 17px;
	font-weight: 800;
	color: var(--primary);
}

/* Guest / Empty Card */
.center-card {
	background: #FFFFFF;
	border: 1px solid var(--border);
	border-radius: var(--radius-lg);
	padding: 48px 24px;
	text-align: center;
	box-shadow: var(--shadow-lg);
}

.center-card h2 {
	font-size: 24px;
	font-weight: 800;
	margin-bottom: 8px;
}

.center-card p {
	font-size: 14px;
	color: var(--text-muted);
	margin-bottom: 22px;
}

.btn-group {
	display: flex;
	justify-content: center;
	gap: 12px;
	flex-wrap: wrap;
}

.btn-primary {
	padding: 12px 26px;
	border-radius: 12px;
	background: var(--primary);
	color: #FFFFFF;
	font-size: 14px;
	font-weight: 700;
}

.btn-primary:hover {
	background: var(--primary-dark);
}

.btn-secondary {
	padding: 12px 24px;
	border-radius: 12px;
	background: var(--bg-secondary);
	color: var(--primary);
	font-size: 14px;
	font-weight: 700;
}

@media (max-width: 640px) {
	.account-card {
		padding: 20px;
	}

	.main-wrap {
		padding: 0 16px 48px;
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
				<a href="Cart.jsp" class="nav-link">
					<span>Cart</span>
					<span class="cart-badge"><%= cartCount %></span>
				</a>
				<a href="Profile.jsp" class="nav-link active">Profile</a>
			</div>
		</div>
	</nav>

	<!-- Hero Header -->
	<header class="profile-hero">
		<div class="hero-inner">
			<h1><%= loggedInUser != null ? ("Welcome, " + username) : "Your Foodie Account" %></h1>
			<p>Manage your Foodie profile details and track all your placed orders</p>
		</div>
	</header>

	<main class="main-wrap">

		<% if (loggedInUser != null) { %>

			<!-- User Profile Card -->
			<section class="account-card">
				<div class="account-left">
					<div class="avatar-circle"><%= userInitial %></div>
					<div class="user-meta">
						<h2><%= username %></h2>
						<p><%= loggedInUser.getEmail() != null ? loggedInUser.getEmail() : "" %></p>
						<span class="role-pill">
							<%= loggedInUser.getRole() != null ? loggedInUser.getRole() : "CUSTOMER" %> &bull; ID #<%= loggedInUser.getUserId() %>
						</span>
					</div>
				</div>

				<div class="account-stats">
					<div class="stat-box">
						<strong><%= userOrders.size() %></strong>
						<span>Total Orders</span>
					</div>
					<div class="stat-box">
						<strong>&#8377;<%= String.format("%.2f", totalSpent) %></strong>
						<span>Total Spent</span>
					</div>
					<form action="Profile.jsp" method="post" style="margin:0;">
						<input type="hidden" name="action" value="logout">
						<button type="submit" class="logout-btn">Logout</button>
					</form>
				</div>
			</section>

			<!-- Order History -->
			<section>
				<div class="section-head">
					<h2>Your Order History</h2>
					<a href="RestaurantServlet" class="btn-secondary">Order Again</a>
				</div>

				<% if (!userOrders.isEmpty()) { %>
				<div class="orders-list">
					<%
					for (Order ord : userOrders) {
						String restCacheKey = "cachedRestaurant_" + ord.getRestaurantId();
						Restaurant ordRest = (Restaurant) session.getAttribute(restCacheKey);
						if (ordRest == null && ord.getRestaurantId() > 0) {
							try {
								if (restDao == null) restDao = new RestaurantDAOImp();
								ordRest = restDao.getRestaurant(ord.getRestaurantId());
								if (ordRest != null) session.setAttribute(restCacheKey, ordRest);
							} catch (Exception ignored) {}
						}
						String ordRestName = (ordRest != null && ordRest.getRestaurantName() != null)
								? ordRest.getRestaurantName() : ("Restaurant #" + ord.getRestaurantId());
						String ordFallbackImg = (ordRest != null && ordRest.getImagePath() != null)
								? ordRest.getImagePath() : "Images/paradise.jpg";
						String ordDateText = (ord.getOrderDate() != null) ? dateFmt.format(ord.getOrderDate()) : "Recent Order";

						List<OrderItem> ordItems = new ArrayList<>();
						if (orderDao != null) {
							try {
								List<OrderItem> fetched = orderDao.getOrderItems(ord.getOrderId());
								if (fetched != null) ordItems = fetched;
							} catch (Exception ignored) {}
						}
					%>
					<article class="order-card">
						<div class="order-top">
							<div>
								<div class="order-rest"><%= ordRestName %></div>
								<div class="order-sub">Order #<%= ord.getOrderId() %> &bull; <%= ordDateText %></div>
							</div>
							<div class="order-badges">
								<span class="pay-pill"><%= ord.getPaymentMode() %></span>
								<span class="status-pill"><%= ord.getStatus() %></span>
							</div>
						</div>

						<% if (!ordItems.isEmpty()) { %>
						<div class="order-items-grid">
							<%
							for (OrderItem oi : ordItems) {
								String mKey = "cachedMenu_" + oi.getMenuId();
								Menu m = (Menu) session.getAttribute(mKey);
								if (m == null) {
									try {
										if (menuDao == null) menuDao = new MenuDAOImp();
										m = menuDao.getMenu(oi.getMenuId());
										if (m != null) session.setAttribute(mKey, m);
									} catch (Exception ignored) {}
								}
								String dName = (m != null && m.getItemName() != null) ? m.getItemName() : ("Item #" + oi.getMenuId());
								String dImg = (m != null && m.getImagePath() != null) ? m.getImagePath() : ordFallbackImg;
							%>
							<div class="order-dish">
								<img src="<%= request.getContextPath() %>/<%= dImg %>" alt="<%= dName %>" loading="lazy">
								<div>
									<h4><%= dName %></h4>
									<p>Qty: <%= oi.getQuantity() %> &times; &#8377;<%= String.format("%.2f", oi.getPrice()) %></p>
								</div>
							</div>
							<% } %>
						</div>
						<% } %>

						<div class="order-bottom">
							<span>Deliver to: <strong><%= ord.getCustomerName() %></strong> &bull; <%= ord.getAddress() %></span>
							<span class="order-total">Total: &#8377;<%= String.format("%.2f", ord.getTotalAmount()) %></span>
						</div>
					</article>
					<% } %>
				</div>
				<% } else { %>
				<div class="center-card" style="box-shadow: var(--shadow-sm);">
					<h2>No Orders Yet</h2>
					<p>You haven't placed any orders yet. Explore local restaurants to order your first meal!</p>
					<a href="RestaurantServlet" class="btn-primary">Explore Restaurants</a>
				</div>
				<% } %>
			</section>

		<% } else { %>

			<!-- Guest Prompt -->
			<section class="center-card">
				<h2>Sign In to View Your Profile</h2>
				<p>Login or create a free Foodie account to view your account details and track your orders.</p>
				<div class="btn-group">
					<a href="login.html" class="btn-primary">Login Now</a>
					<a href="Register.html" class="btn-secondary">Create Account</a>
				</div>
			</section>

		<% } %>

	</main>

</body>
</html>