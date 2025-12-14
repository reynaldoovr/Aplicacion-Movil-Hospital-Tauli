package com.monitoritzaciourgencies.monitoritzaciourgencies;

import org.springframework.boot.CommandLineRunner;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.context.annotation.Bean;

import javax.sql.DataSource;
import javax.xml.crypto.Data;
import java.sql.Connection;
import java.sql.SQLException;


@SpringBootApplication
public class MonitoritzacioUrgenciesApplication {

  public static void main(String[] args) {
    SpringApplication.run(MonitoritzacioUrgenciesApplication.class, args);
  }

  @Bean
  public CommandLineRunner testConnection(DataSource dataSource) {
    return args -> {
      try (Connection conn = dataSource.getConnection()) {
        System.out.println("Correct connexion with DB : " + conn.getMetaData().getURL());
      } catch (SQLException e) {
        System.out.println("Error with connexion " + e.getMessage());
      }
    };
  }
}
