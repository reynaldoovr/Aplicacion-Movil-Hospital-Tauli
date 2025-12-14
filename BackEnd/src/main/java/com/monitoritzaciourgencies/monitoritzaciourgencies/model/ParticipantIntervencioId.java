package com.monitoritzaciourgencies.monitoritzaciourgencies.model;

import java.io.Serializable;

public class ParticipantIntervencioId implements Serializable {
    private Intervencio intervencio;
    private Usuari usuari;

    public ParticipantIntervencioId() {}

    public ParticipantIntervencioId(Intervencio intervencio, Usuari usuari) {
        this.intervencio = intervencio;
        this.usuari = usuari;
    }

    public Intervencio getIntervencio() {
        return intervencio;
    }

    public void setIntervencio(Intervencio intervencio) {
        this.intervencio = intervencio;
    }

    public Usuari getUsuari() {
        return usuari;
    }

    public void setUsuari(Usuari usuari) {
        this.usuari = usuari;
    }

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (o == null || getClass() != o.getClass()) return false;
        ParticipantIntervencioId that = (ParticipantIntervencioId) o;
        return intervencio.equals(that.intervencio) && usuari.equals(that.usuari);
    }

    @Override
    public int hashCode() {
        return 31 * intervencio.hashCode() + usuari.hashCode();
    }
}
