package com.food.Model;

public class TastePreference {

    private int preferenceId;
    private int userId;
    private String foodPreference;     // VEG, NON_VEG, BOTH
    private String spicePreference;    // MILD, MEDIUM, SPICY
    private String budgetRange;        // UNDER_100, 100_200, 200_300, ABOVE_300
    private String foodCategory;       // BIRYANI, PIZZA, BURGER, CHINESE, SOUTH_INDIAN, DESSERTS, ANY
    private String texturePreference;  // CRISPY, JUICY, GRAVY, DRY, NONE
    private String portionPreference;  // SMALL, MEDIUM, LARGE

    // Per-customer learned adjustments from TasteFeedback
    private int spiceBias;
    private int oilPenalty;
    private int portionBias;

    public TastePreference() {
        this.foodPreference = "BOTH";
        this.spicePreference = "MEDIUM";
        this.budgetRange = "200_300";
        this.foodCategory = "ANY";
        this.texturePreference = "NONE";
        this.portionPreference = "MEDIUM";
    }

    public TastePreference(int userId, String foodPreference, String spicePreference,
                           String budgetRange, String foodCategory,
                           String texturePreference, String portionPreference) {
        this.userId = userId;
        this.foodPreference = foodPreference;
        this.spicePreference = spicePreference;
        this.budgetRange = budgetRange;
        this.foodCategory = foodCategory;
        this.texturePreference = texturePreference;
        this.portionPreference = portionPreference;
    }

    public int getPreferenceId() {
        return preferenceId;
    }

    public void setPreferenceId(int preferenceId) {
        this.preferenceId = preferenceId;
    }

    public int getUserId() {
        return userId;
    }

    public void setUserId(int userId) {
        this.userId = userId;
    }

    public String getFoodPreference() {
        return foodPreference;
    }

    public void setFoodPreference(String foodPreference) {
        this.foodPreference = foodPreference;
    }

    public String getSpicePreference() {
        return spicePreference;
    }

    public void setSpicePreference(String spicePreference) {
        this.spicePreference = spicePreference;
    }

    public String getBudgetRange() {
        return budgetRange;
    }

    public void setBudgetRange(String budgetRange) {
        this.budgetRange = budgetRange;
    }

    public String getFoodCategory() {
        return foodCategory;
    }

    public void setFoodCategory(String foodCategory) {
        this.foodCategory = foodCategory;
    }

    public String getTexturePreference() {
        return texturePreference;
    }

    public void setTexturePreference(String texturePreference) {
        this.texturePreference = texturePreference;
    }

    public String getPortionPreference() {
        return portionPreference;
    }

    public void setPortionPreference(String portionPreference) {
        this.portionPreference = portionPreference;
    }

    public int getSpiceBias() {
        return spiceBias;
    }

    public void setSpiceBias(int spiceBias) {
        this.spiceBias = spiceBias;
    }

    public int getOilPenalty() {
        return oilPenalty;
    }

    public void setOilPenalty(int oilPenalty) {
        this.oilPenalty = oilPenalty;
    }

    public int getPortionBias() {
        return portionBias;
    }

    public void setPortionBias(int portionBias) {
        this.portionBias = portionBias;
    }

    @Override
    public String toString() {
        return "TastePreference [userId=" + userId + ", foodPreference=" + foodPreference
                + ", spicePreference=" + spicePreference + ", budgetRange=" + budgetRange
                + ", foodCategory=" + foodCategory + ", texturePreference=" + texturePreference
                + ", portionPreference=" + portionPreference + "]";
    }
}