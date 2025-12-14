package com.monitoritzaciourgencies.monitoritzaciourgencies.model;

import jakarta.persistence.*;

@Entity
@Table(name = "pas_protocol")
public class PasProtocol {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "pas_protocol_id")
    private Integer pasProtocolId;

    @ManyToOne
    @JoinColumn(name = "protocol_id", nullable = false)
    private Protocol protocol;

    @Column(name = "numero_cicle", nullable = false)
    private Integer numeroCicle;

    @Column(name = "descarregues", columnDefinition = "TEXT")
    private String descarregues;

    @Column(name = "dosis", columnDefinition = "TEXT")
    private String dosis;

    @Column(name = "farmacs", columnDefinition = "TEXT")
    private String farmacs;

    public Integer getPasProtocolId() {
        return pasProtocolId;
    }

    public void setPasProtocolId(Integer pasProtocolId) {
        this.pasProtocolId = pasProtocolId;
    }

    public Protocol getProtocol() {
        return protocol;
    }

    public void setProtocol(Protocol protocol) {
        this.protocol = protocol;
    }

    public Integer getNumeroCicle() {
        return numeroCicle;
    }

    public void setNumeroCicle(Integer numeroCicle) {
        this.numeroCicle = numeroCicle;
    }

    public String getDescarregues() {
        return descarregues;
    }

    public void setDescarregues(String descarregues) {
        this.descarregues = descarregues;
    }

    public String getDosis() {
        return dosis;
    }

    public void setDosis(String dosis) {
        this.dosis = dosis;
    }

    public String getFarmacs() {
        return farmacs;
    }

    public void setFarmacs(String farmacs) {
        this.farmacs = farmacs;
    }
}
