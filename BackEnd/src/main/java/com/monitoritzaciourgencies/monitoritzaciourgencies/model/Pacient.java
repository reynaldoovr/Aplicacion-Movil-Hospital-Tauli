package com.monitoritzaciourgencies.monitoritzaciourgencies.model;

import jakarta.persistence.*;
import java.util.Set;

@Entity
@Table(name = "pacient")
public class Pacient {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "pacient_id")
    private Integer pacientId;

    @Column(name = "nom", length = 50, nullable = true)
    private String nom;

    @Column(name = "cognoms", length = 50, nullable = true)
    private String cognoms;

    @Column(name = "edat", nullable = true)
    private Integer edat;

    @Column(name = "pes", nullable = true)
    private Float pes;

    @Column(name = "temperatura", nullable = true)
    private Float temperatura;

    @Column(name = "mesos", nullable = true)
    private Integer mesos;

    @OneToMany(mappedBy = "pacient")
    private Set<Intervencio> intervencions;

    public Integer getPacientId() {
        return pacientId;
    }

    public void setPacientId(Integer pacientId) {
        this.pacientId = pacientId;
    }

    public String getNom() {
        return nom;
    }

    public void setNom(String nom) {
        this.nom = nom;
    }

    public String getCognoms() {
        return cognoms;
    }

    public void setCognoms(String cognoms) {
        this.cognoms = cognoms;
    }

    public Integer getEdat() {
        return edat;
    }

    public void setEdat(Integer edat) {
        this.edat = edat;
    }

    public Float getPes() {
        return pes;
    }

    public void setPes(Float pes) {
        this.pes = pes;
    }

    public Float getTemperatura() {
        return temperatura;
    }

    public void setTemperatura(Float temperatura) {
        this.temperatura = temperatura;
    }

    public Integer getMesos() {
        return mesos;
    }

    public void setMesos(Integer mesos) {
        this.mesos = mesos;
    }

    public Set<Intervencio> getIntervencions() {
        return intervencions;
    }

    public void setIntervencions(Set<Intervencio> intervencions) {
        this.intervencions = intervencions;
    }
}
