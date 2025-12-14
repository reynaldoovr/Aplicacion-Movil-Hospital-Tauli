package com.monitoritzaciourgencies.monitoritzaciourgencies.util;

import org.springframework.stereotype.Component;
import java.util.HashMap;
import java.util.Map;

@Component
public class DosisCalculator {
    
    public static Map<String, Double> calcularDosis(String dosisText, Double pesPacient) {
        Map<String, Double> dosisCalculades = new HashMap<>();
        
        if (dosisText == null || dosisText.trim().isEmpty() || pesPacient == null || pesPacient <= 0) {
            return dosisCalculades; 
        }

        String[] dosisArray = dosisText.split("\\\\n|\\r?\\n");
        
        for (String dosis : dosisArray) {
            if (dosis == null || dosis.trim().isEmpty()) continue; 
            
            if (dosis.contains("Adrenalina")) {
                Double dosisAdrenalina = pesPacient * 0.1;
                Double finalDosis = Math.min(dosisAdrenalina, 10.0);
                dosisCalculades.put("Adrenalina", finalDosis);
            } else if (dosis.contains("Amiodarona")) {
                Double dosisAmiodarona = pesPacient * 5;
                Double maxDosis = 300.0; 
                
                if (dosis.contains("màxim 150mg")) {
                    maxDosis = 150.0;
                }
                
                Double finalDosis = Math.min(dosisAmiodarona, maxDosis);
                dosisCalculades.put("Amiodarona", finalDosis);
            }
        }
        
        return dosisCalculades;
    }
    
    public static Double calcularDescarrega(String descarregaText, Double pesPacient) {
        if (descarregaText == null || descarregaText.trim().isEmpty() || pesPacient == null || pesPacient <= 0) {
            return null;
        }
        
        Double result = null;
        if (descarregaText.contains("4J/kg")) {
            result = pesPacient * 4;
        } else if (descarregaText.contains("6J/kg")) {
            result = pesPacient * 6;
        } else if (descarregaText.contains("8J/kg")) {
            result = pesPacient * 8;
        }
        
        return result;
    }
} 