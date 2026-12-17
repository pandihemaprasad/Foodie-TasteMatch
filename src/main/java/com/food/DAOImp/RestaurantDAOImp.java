package com.food.DAOImp;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

import com.food.DAO.RestaurantDAO;
import com.food.Model.Restaurant;

public class RestaurantDAOImp implements RestaurantDAO {

    private Connection connection;

    public RestaurantDAOImp() throws ClassNotFoundException, SQLException {

        Class.forName("com.mysql.cj.jdbc.Driver");

        connection = DriverManager.getConnection(
                "jdbc:mysql://localhost:3306/food_delivery_app",
                "root",
                "root");
        System.out.println("Connection created");
    }

    @Override
    public void addRestaurant(Restaurant restaurant) {

        String INSERT_QUERY =
                "INSERT INTO Restaurant(RestaurantName,CuisineType,DeliveryTime,Address,Rating,IsActive,ImagePath) VALUES(?,?,?,?,?,?,?)";

        try {

            PreparedStatement stm =
                    connection.prepareStatement(INSERT_QUERY);

            stm.setString(1, restaurant.getRestaurantName());
            stm.setString(2, restaurant.getCuisineType());
            stm.setInt(3, restaurant.getDeliveryTime());
            stm.setString(4, restaurant.getAddress());
            stm.setFloat(5, restaurant.getRating());
            stm.setBoolean(6, restaurant.isActive());
            stm.setString(7, restaurant.getImagePath());

            stm.executeUpdate();

            System.out.println("Restaurant Added Successfully");

        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    @Override
    public Restaurant getRestaurant(int restaurantId) {

        Restaurant restaurant = null;

        String SELECT_QUERY =
                "SELECT * FROM Restaurant WHERE RestaurantId=?";

        try {

            PreparedStatement stm =
                    connection.prepareStatement(SELECT_QUERY);

            stm.setInt(1, restaurantId);

            ResultSet res = stm.executeQuery();

            if (res.next()) {

                restaurant = new Restaurant(
                        res.getInt("RestaurantId"),
                        res.getString("RestaurantName"),
                        res.getString("CuisineType"),
                        res.getInt("DeliveryTime"),
                        res.getString("Address"),
                        res.getFloat("Rating"),
                        res.getBoolean("IsActive"),
                        res.getString("ImagePath"));
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return restaurant;
    }

    @Override
    public void updateRestaurant(Restaurant restaurant) {

        String UPDATE_QUERY =
                "UPDATE Restaurant SET RestaurantName=?,CuisineType=?,DeliveryTime=?,Address=?,Rating=?,IsActive=?,ImagePath=? WHERE RestaurantId=?";

        try {

            PreparedStatement stm =
                    connection.prepareStatement(UPDATE_QUERY);

            stm.setString(1, restaurant.getRestaurantName());
            stm.setString(2, restaurant.getCuisineType());
            stm.setInt(3, restaurant.getDeliveryTime());
            stm.setString(4, restaurant.getAddress());
            stm.setFloat(5, restaurant.getRating());
            stm.setBoolean(6, restaurant.isActive());
            stm.setString(7, restaurant.getImagePath());
            stm.setInt(8, restaurant.getRestaurantId());

            stm.executeUpdate();

            System.out.println("Restaurant Updated Successfully");

        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    @Override
    public void deleteRestaurant(int restaurantId) {

        String DELETE_QUERY =
                "DELETE FROM Restaurant WHERE RestaurantId=?";

        try {

            PreparedStatement stm =
                    connection.prepareStatement(DELETE_QUERY);

            stm.setInt(1, restaurantId);

            stm.executeUpdate();

            System.out.println("Restaurant Deleted Successfully");

        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    @Override
    public List<Restaurant> getAllRestaurants() {

        List<Restaurant> list = new ArrayList<>();

        String SELECT_ALL_QUERY =
                "SELECT * FROM Restaurant";

        try {

            PreparedStatement stm =
                    connection.prepareStatement(SELECT_ALL_QUERY);

            ResultSet res = stm.executeQuery();

            while (res.next()) {

                Restaurant restaurant =
                        new Restaurant(
                                res.getInt("RestaurantId"),
                                res.getString("RestaurantName"),
                                res.getString("CuisineType"),
                                res.getInt("DeliveryTime"),
                                res.getString("Address"),
                                res.getFloat("Rating"),
                                res.getBoolean("IsActive"),
                                res.getString("ImagePath"));

                list.add(restaurant);
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return list;
    }
}