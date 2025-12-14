package com.monitoritzaciourgencies.monitoritzaciourgencies.util;

import org.springframework.stereotype.Component;

@Component
public class PesCalculator {

    public float calcular(Integer edadAnys, Integer mesos) {
        if (edadAnys != null && edadAnys == 0 && mesos != null && mesos >= 1 && mesos <= 11) {
            return calcularPesNado(mesos);
        }

        if (edadAnys != null && edadAnys > 0) {
            return calcularPesPacient(edadAnys);
        }

        return -1f;
    }

    public float calcular(Integer edadAnys) {
        return calcular(edadAnys, null);
    }

    private float calcularPesNado(int meses) {
        if (meses < 1 || meses > 11) {
            return -1f;
        }

        return (meses * 0.5f) + 4.0f;
    }

    private float calcularPesPacient(int edadAnys) {
        if (edadAnys <= 0 || edadAnys > 15)
            return -1f;

        if (edadAnys >= 1 && edadAnys <= 6) {
            return (edadAnys * 2f) + 8f;
        } else if (edadAnys >= 7 && edadAnys <= 12) {
            return (edadAnys * 3f) + 7f;
        } else if (edadAnys >= 13 && edadAnys <= 15) {
            return edadAnys * 4f;
        }

        return -1f;
    }
}
