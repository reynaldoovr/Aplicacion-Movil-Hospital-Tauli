package com.monitoritzaciourgencies.monitoritzaciourgencies.model;

import jakarta.persistence.*;
import java.time.LocalDateTime;
import java.util.Set;

@Entity
@Table(name = "intervencio")
public class Intervencio {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "intervencio_id")
    private Integer intervencioId;

    @ManyToOne
    @JoinColumn(name = "pacient_id", nullable = false)
    private Pacient pacient;

    @ManyToOne
    @JoinColumn(name = "protocol_id", nullable = false)
    private Protocol protocol;

    @Column(name = "data_hora_inici", nullable = false)
    private LocalDateTime dataHoraInici;

    @Column(name = "data_hora_fi")
    private LocalDateTime dataHoraFi;

    @Column(name = "ritme_inicial", length = 50)
    private String ritmeInicial;

    @Column(name = "ritme_final", length = 50)
    private String ritmeFinal;

    @Column(name = "box", length = 20)
    private String box;

    @Column(name = "estat", length = 50)
    private String estat;

    @Column(name = "notes_finals", columnDefinition = "TEXT")
    private String notesFinals;

    @OneToMany(mappedBy = "intervencio")
    private Set<ParticipantIntervencio> participantIntervencions;

    public Integer getIntervencioId() {
        return intervencioId;
    }

    public void setIntervencioId(Integer intervencioId) {
        this.intervencioId = intervencioId;
    }

    public Pacient getPacient() {
        return pacient;
    }

    public void setPacient(Pacient pacient) {
        this.pacient = pacient;
    }

    public Protocol getProtocol() {
        return protocol;
    }

    public void setProtocol(Protocol protocol) {
        this.protocol = protocol;
    }

    public LocalDateTime getDataHoraInici() {
        return dataHoraInici;
    }

    public void setDataHoraInici(LocalDateTime dataHoraInici) {
        this.dataHoraInici = dataHoraInici;
    }

    public LocalDateTime getDataHoraFi() {
        return dataHoraFi;
    }

    public void setDataHoraFi(LocalDateTime dataHoraFi) {
        this.dataHoraFi = dataHoraFi;
    }

    public String getRitmeInicial() {
        return ritmeInicial;
    }

    public void setRitmeInicial(String ritmeInicial) {
        this.ritmeInicial = ritmeInicial;
    }

    public String getRitmeFinal() {
        return ritmeFinal;
    }

    public void setRitmeFinal(String ritmeFinal) {
        this.ritmeFinal = ritmeFinal;
    }

    public String getBox() {
        return box;
    }

    public void setBox(String box) {
        this.box = box;
    }

    public String getEstat() {
        return estat;
    }

    public void setEstat(String estat) {
        this.estat = estat;
    }

    public String getNotesFinals() {
        return notesFinals;
    }

    public void setNotesFinals(String notesFinals) {
        this.notesFinals = notesFinals;
    }

    public Set<ParticipantIntervencio> getParticipantIntervencions() {
        return participantIntervencions;
    }

    public void setParticipantIntervencions(Set<ParticipantIntervencio> participantIntervencions) {
        this.participantIntervencions = participantIntervencions;
    }
}
