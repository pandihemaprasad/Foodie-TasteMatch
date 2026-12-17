package com.food.Model;

import java.util.ArrayList;
import java.util.List;

public class TasteMatchResult implements Comparable<TasteMatchResult> {

    private Menu menu;
    private Restaurant restaurant;
    private int matchPercentage;
    private String detectedDiet;
    private String detectedCategory;
    private List<String> matchReasons;
    private String existingFeedback;

    public TasteMatchResult() {
        this.matchReasons = new ArrayList<>();
    }

    public TasteMatchResult(Menu menu, Restaurant restaurant, int matchPercentage,
                            String detectedDiet, String detectedCategory,
                            List<String> matchReasons) {
        this.menu = menu;
        this.restaurant = restaurant;
        this.matchPercentage = Math.max(0, Math.min(100, matchPercentage));
        this.detectedDiet = detectedDiet;
        this.detectedCategory = detectedCategory;
        this.matchReasons = (matchReasons != null) ? matchReasons : new ArrayList<>();
    }

    public Menu getMenu() {
        return menu;
    }

    public void setMenu(Menu menu) {
        this.menu = menu;
    }

    public Restaurant getRestaurant() {
        return restaurant;
    }

    public void setRestaurant(Restaurant restaurant) {
        this.restaurant = restaurant;
    }

    public int getMatchPercentage() {
        return matchPercentage;
    }

    public void setMatchPercentage(int matchPercentage) {
        this.matchPercentage = Math.max(0, Math.min(100, matchPercentage));
    }

    public String getDetectedDiet() {
        return detectedDiet;
    }

    public void setDetectedDiet(String detectedDiet) {
        this.detectedDiet = detectedDiet;
    }

    public String getDetectedCategory() {
        return detectedCategory;
    }

    public void setDetectedCategory(String detectedCategory) {
        this.detectedCategory = detectedCategory;
    }

    public List<String> getMatchReasons() {
        return matchReasons;
    }

    public void setMatchReasons(List<String> matchReasons) {
        this.matchReasons = (matchReasons != null) ? matchReasons : new ArrayList<>();
    }

    public void addMatchReason(String reason) {
        if (reason != null && !reason.trim().isEmpty()) {
            this.matchReasons.add(reason);
        }
    }

    public String getExistingFeedback() {
        return existingFeedback;
    }

    public void setExistingFeedback(String existingFeedback) {
        this.existingFeedback = existingFeedback;
    }

    @Override
    public int compareTo(TasteMatchResult other) {
        int scoreDiff = Integer.compare(other.matchPercentage, this.matchPercentage);
        if (scoreDiff != 0) {
            return scoreDiff;
        }
        float thisRating = (this.menu != null) ? this.menu.getRating() : 0f;
        float otherRating = (other.menu != null) ? other.menu.getRating() : 0f;
        return Float.compare(otherRating, thisRating);
    }
}