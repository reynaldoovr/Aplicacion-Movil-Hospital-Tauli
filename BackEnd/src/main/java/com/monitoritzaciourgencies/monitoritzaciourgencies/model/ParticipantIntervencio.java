package com.monitoritzaciourgencies.monitoritzaciourgencies.model;

import jakarta.persistence.*;

@Entity
@Table(name = "participantintervencio")
@IdClass(ParticipantIntervencioId.class)
public class ParticipantIntervencio {
    @Id
    @ManyToOne
    @JoinColumn(name = "intervencio_id")
    private Intervencio intervencio;

    @Id
    @ManyToOne
    @JoinColumn(name = "usuari_id")
    private Usuari usuari;

    @Column(name = "rol_durant_intervencio", length = 50)
    private String rolDurantIntervencio;

    public ParticipantIntervencio() {}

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

    public String getRolDurantIntervencio() {
        return rolDurantIntervencio;
    }

    public void setRolDurantIntervencio(String rolDurantIntervencio) {
        this.rolDurantIntervencio = rolDurantIntervencio;
    }
}
