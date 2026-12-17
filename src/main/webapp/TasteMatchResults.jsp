<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ page import="java.util.List"%>
<%@ page import="java.util.ArrayList"%>
<%@ page import="com.food.Model.TasteMatchResult"%>
<%@ page import="com.food.Model.TastePreference"%>
<%@ page import="com.food.Model.Menu"%>
<%@ page import="com.food.Model.Restaurant"%>
<%@ page import="com.food.Model.User"%>
<%@ page import="com.food.Model.Cart"%>
<%@ page import="com.food.Model.CartItem"%>

<%
List<TasteMatchResult> recommendations =
		(List<TasteMatchResult>) request.getAttribute("recommendations");
if (recommendations == null) {
	recommendations = new ArrayList<>();
}

TastePreference pref = (TastePreference) request.getAttribute("tastePreference");
if (pref == null) {
	pref = (TastePreference) session.getAttribute("tastePreference");
}
if (pref == null) {
	pref = new TastePreference();
}

String errorMessage = (String) request.getAttribute("errorMessage");
String feedbackSaved = request.getParameter("feedbackSaved");

User loggedInUser = (User) session.getAttribute("user");
Cart cart = (Cart) session.getAttribute("cart");
int cartCount = 0;
if (cart != null && cart.getItems() != null) {
	for (CartItem ci : cart.getItems().values()) {
		cartCount += ci.getQuantity();
	}
}
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Your TasteMatch Recommendations — Foodie</title>
<link rel="stylesheet" href="css/TasteMatch.css">
</head>
<body>

	<!-- Sticky Navbar -->
	<nav class="tm-navbar">
		<div class="tm-nav-inner">
			<a href="RestaurantServlet" class="tm-logo">
				<span class="tm-logo-badge" aria-hidden="true">
					<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round">
						<path d="M3 2v7c0 1.1.9 2 2 2h4a2 2 0 0 0 2-2V2"/>
						<path d="M7 2v20"/>
						<path d="M21 15V2v0a5 5 0 0 0-5 5v6c0 1.1.9 2 2 2h3Zm0 0v7"/>
					</svg>
				</span>
				<span>Foodie</span>
			</a>

			<div class="tm-nav-links">
				<a href="RestaurantServlet" class="tm-nav-link">Home</a>
				<a href="TasteMatch.jsp" class="tm-nav-link active">TasteMatch &#10024;</a>
				<a href="Cart.jsp" class="tm-nav-link">
					<span>Cart</span>
					<span class="tm-cart-badge"><%= cartCount %></span>
				</a>
				<% if (loggedInUser != null) { %>
					<a href="Profile.jsp" class="tm-nav-link">Hi, <%= loggedInUser.getUsername() %></a>
				<% } else { %>
					<a href="login.html" class="tm-nav-link">Login</a>
				<% } %>
			</div>
		</div>
	</nav>

	<!-- Hero Header -->
	<header class="tm-hero">
		<div class="tm-hero-inner">
			<div>
				<span class="tm-eyebrow">Sorted Highest to Lowest Match</span>
				<h1>These dishes match your taste preferences!</h1>
				<p>
					Found <strong><%= recommendations.size() %></strong> real dishes from our partner restaurants ranked by your Foodie TasteMatch score.
				</p>
			</div>
		</div>
	</header>

	<main class="tm-main">

		<!-- Preference Summary & Edit Toolbar -->
		<section class="tm-summary-bar">
			<div>
				<h2 style="font-size:18px; font-weight:800;">Active Taste Profile</h2>
				<div class="tm-chip-row">
					<span class="tm-chip">Diet: <%= pref.getFoodPreference() %></span>
					<span class="tm-chip">Spice: <%= pref.getSpicePreference() %></span>
					<span class="tm-chip">Budget: <%= pref.getBudgetRange().replace("_", " - ") %></span>
					<span class="tm-chip">Category: <%= pref.getFoodCategory().replace("_", " ") %></span>
					<span class="tm-chip">Texture: <%= pref.getTexturePreference() %></span>
					<span class="tm-chip">Portion: <%= pref.getPortionPreference() %></span>
				</div>
			</div>

			<a href="TasteMatch.jsp" class="tm-change-btn">Change Preferences</a>
		</section>

		<% if ("1".equals(feedbackSaved)) { %>
			<div class="tm-alert ok">
				Your taste feedback was saved! Your future recommendations will automatically adapt.
			</div>
		<% } %>

		<% if (errorMessage != null) { %>
			<div class="tm-alert err"><%= errorMessage %></div>
		<% } %>

		<% if (!recommendations.isEmpty()) { %>

			<div class="tm-results-grid" id="resultsGrid">
				<%
				for (TasteMatchResult res : recommendations) {
					Menu m = res.getMenu();
					Restaurant r = res.getRestaurant();
					if (m == null) continue;

					String restName = (r != null && r.getRestaurantName() != null)
							? r.getRestaurantName() : "Partner Restaurant";
					int restId = (r != null) ? r.getRestaurantId() : m.getRestaurantId();
					int pct = res.getMatchPercentage();
					String pastFb = res.getExistingFeedback();
				%>
				<article class="tm-result-card">
					<div class="tm-card-media">
						<img src="<%= request.getContextPath() %>/<%= m.getImagePath() %>"
						     alt="<%= m.getItemName() %>"
						     loading="lazy"
						     decoding="async">

						<% if (!"Unspecified".equals(res.getDetectedDiet())) { %>
							<span class="tm-diet-pill"><%= res.getDetectedDiet() %></span>
						<% } %>

						<span class="tm-match-badge <%= pct >= 80 ? "high" : "" %>">
							<%= pct %>% Match
						</span>
					</div>

					<div class="tm-card-body">
						<div class="tm-rest-row">
							<span><%= restName %></span>
							<span><%= res.getDetectedCategory() %></span>
						</div>

						<h3 class="tm-dish-name"><%= m.getItemName() %></h3>

						<div class="tm-price-line">
							<span class="tm-price">&#8377;<%= String.format("%.2f", m.getPrice()) %></span>
							<span style="font-size:13px; font-weight:700; color:#15803D;">&#9733; <%= m.getRating() %></span>
						</div>

						<div class="tm-match-bar-wrap" aria-label="Match score <%= pct %> percent">
							<div class="tm-match-bar-fill" style="width:<%= pct %>%;"></div>
						</div>

						<ul class="tm-reasons-list">
							<% for (String reason : res.getMatchReasons()) { %>
								<li><%= reason %></li>
							<% } %>
						</ul>

						<div class="tm-card-actions">
							<form action="CartServlet" method="post" class="tm-cart-form" style="margin:0;">
								<input type="hidden" name="menuId" value="<%= m.getMenuId() %>">
								<input type="hidden" name="restaurantId" value="<%= m.getRestaurantId() %>">
								<input type="hidden" name="quantity" value="1">
								<input type="hidden" name="action" value="add">
								<button type="submit" class="tm-add-cart-btn">Add to Cart</button>
							</form>

							<a href="menu?restaurantID=<%= restId %>" class="tm-view-rest-btn">
								View Restaurant
							</a>
						</div>

						<!-- Taste Learning Feedback -->
						<div class="tm-feedback-box">
							<% if (loggedInUser != null) { %>
							<form action="TasteFeedbackServlet" method="post" class="tm-feedback-form">
								<input type="hidden" name="menuId" value="<%= m.getMenuId() %>">
								<label class="tm-feedback-label">Tried this dish? Teach TasteMatch:</label>
								<div class="tm-feedback-row">
									<select name="feedbackType" class="tm-feedback-select" required>
										<option value="">Select feedback...</option>
										<option value="PERFECT_TASTE" <%= "PERFECT_TASTE".equals(pastFb) ? "selected" : "" %>>Perfect taste</option>
										<option value="LOVED_THIS_DISH" <%= "LOVED_THIS_DISH".equals(pastFb) ? "selected" : "" %>>Loved this dish</option>
										<option value="TOO_SPICY" <%= "TOO_SPICY".equals(pastFb) ? "selected" : "" %>>Too spicy</option>
										<option value="LESS_SPICY" <%= "LESS_SPICY".equals(pastFb) ? "selected" : "" %>>Less spicy</option>
										<option value="TOO_OILY" <%= "TOO_OILY".equals(pastFb) ? "selected" : "" %>>Too oily</option>
										<option value="PORTION_TOO_SMALL" <%= "PORTION_TOO_SMALL".equals(pastFb) ? "selected" : "" %>>Portion too small</option>
										<option value="PORTION_TOO_LARGE" <%= "PORTION_TOO_LARGE".equals(pastFb) ? "selected" : "" %>>Portion too large</option>
									</select>
									<button type="submit" class="tm-feedback-btn">Save</button>
								</div>
								<div class="tm-feedback-msg" <%= pastFb == null ? "style=\"display:none;\"" : "" %>>
									<%= pastFb != null ? ("Saved: " + pastFb.replace("_", " ").toLowerCase()) : "" %>
								</div>
							</form>
							<% } else { %>
								<span style="font-size:12px; color:#666666;">
									<a href="login.html" style="color:#E84D36; font-weight:700; text-decoration:underline;">Login</a> to submit personal taste feedback.
								</span>
							<% } %>
						</div>
					</div>
				</article>
				<% } %>
			</div>

			<div id="resultsPagination" style="margin-top:28px; display:flex; justify-content:center; gap:8px; flex-wrap:wrap;"></div>

		<% } else { %>

			<section class="tm-empty-card">
				<h2 style="font-size:24px; font-weight:800; margin-bottom:8px;">No Matching Dishes Found</h2>
				<p style="font-size:14px; color:#666666; margin-bottom:20px;">
					No active menu items matched your exact dietary filter. Try switching food preference or choosing Any Category.
				</p>
				<a href="TasteMatch.jsp" class="tm-change-btn">Adjust Preferences</a>
			</section>

		<% } %>

	</main>

	<script>
	(function() {
		const grid = document.getElementById("resultsGrid");
		const pagination = document.getElementById("resultsPagination");
		const cards = grid ? Array.from(grid.querySelectorAll(".tm-result-card")) : [];
		const PAGE_SIZE = 12;
		let currentPage = 1;

		function renderPage() {
			if (!cards.length) return;
			const totalPages = Math.max(1, Math.ceil(cards.length / PAGE_SIZE));
			if (currentPage > totalPages) currentPage = totalPages;

			const start = (currentPage - 1) * PAGE_SIZE;
			const end = start + PAGE_SIZE;

			cards.forEach(function(card, idx) {
				card.style.display = (idx >= start && idx < end) ? "flex" : "none";
			});

			if (pagination) {
				pagination.innerHTML = "";
				if (cards.length > PAGE_SIZE) {
					for (let p = 1; p <= totalPages; p++) {
						const btn = document.createElement("button");
						btn.type = "button";
						btn.textContent = p;
						btn.style.minWidth = "38px";
						btn.style.height = "38px";
						btn.style.borderRadius = "10px";
						btn.style.border = "1px solid #E8E8E8";
						btn.style.fontWeight = "700";
						btn.style.cursor = "pointer";
						btn.style.background = (p === currentPage) ? "#E84D36" : "#FFFFFF";
						btn.style.color = (p === currentPage) ? "#FFFFFF" : "#252525";
						btn.addEventListener("click", function() {
							currentPage = p;
							renderPage();
							grid.scrollIntoView({ behavior: "smooth", block: "start" });
						});
						pagination.appendChild(btn);
					}
				}
			}
		}

		if (grid) {
			/* Prevent duplicate Add-to-Cart submissions */
			grid.addEventListener("submit", function(e) {
				const cartForm = e.target.closest(".tm-cart-form");
				if (cartForm) {
					const btn = cartForm.querySelector(".tm-add-cart-btn");
					if (btn.disabled) {
						e.preventDefault();
						return;
					}
					btn.disabled = true;
					btn.textContent = "Adding...";
					return;
				}

				/* Submit Taste Feedback via AJAX without full page reload */
				const fbForm = e.target.closest(".tm-feedback-form");
				if (fbForm) {
					e.preventDefault();
					const select = fbForm.querySelector(".tm-feedback-select");
					const btn = fbForm.querySelector(".tm-feedback-btn");
					const msgEl = fbForm.querySelector(".tm-feedback-msg");
					const menuId = fbForm.querySelector('input[name="menuId"]').value;
					const feedbackType = select.value;
					if (!feedbackType) return;

					btn.disabled = true;
					btn.textContent = "...";

					const body = "menuId=" + encodeURIComponent(menuId)
						+ "&feedbackType=" + encodeURIComponent(feedbackType)
						+ "&ajax=true";

					fetch("TasteFeedbackServlet", {
						method: "POST",
						headers: {
							"Content-Type": "application/x-www-form-urlencoded",
							"X-Requested-With": "XMLHttpRequest"
						},
						body: body
					})
					.then(function(r) { return r.json(); })
					.then(function(data) {
						msgEl.style.display = "block";
						msgEl.style.color = data.ok ? "#16A34A" : "#B91C1C";
						msgEl.textContent = data.message;
					})
					.catch(function() {
						msgEl.style.display = "block";
						msgEl.style.color = "#B91C1C";
						msgEl.textContent = "Network error while saving feedback.";
					})
					.finally(function() {
						btn.disabled = false;
						btn.textContent = "Save";
					});
				}
			});
		}

		renderPage();
	})();
	</script>

</body>
</html>