package com.monitoritzaciourgencies.monitoritzaciourgencies.service;

import com.monitoritzaciourgencies.monitoritzaciourgencies.dto.*;
import com.monitoritzaciourgencies.monitoritzaciourgencies.exception.NotFoundException;
import com.monitoritzaciourgencies.monitoritzaciourgencies.mapper.IntervencioMapper;
import com.monitoritzaciourgencies.monitoritzaciourgencies.mapper.TractamentMapper;
import com.monitoritzaciourgencies.monitoritzaciourgencies.model.*;
import com.monitoritzaciourgencies.monitoritzaciourgencies.repository.*;
import com.monitoritzaciourgencies.monitoritzaciourgencies.util.PesCalculator;
import com.monitoritzaciourgencies.monitoritzaciourgencies.util.DosisCalculator;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.*;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class IntervencioService {
    private final IntervencioRepository repo;
    private final PacientRepository pacientRepo;
    private final ProtocolRepository protocolRepo;
    private final IntervencioMapper mapper;
    private final TractamentMapper tractamentMapper;
    private final PesCalculator pesCalc;
    private final PasProtocolRepository pasProtocolRepo;
    private final TractamentRepository tractamentRepo;
    private final UsuariRepository usuariRepo;
    private final ParticipantIntervencioRepository participantIntervencioRepo;
    private final CausaIntervencioRepository causaIntervencioRepo;

    private static final String[] CAUSES_REVERSIBLES_ESTANDARD = {
        "Hipòxia",
        "Hipovolèmia", 
        "Hipotèrmia",
        "Hipopotassèmia",
        "Pneumotòrax a tensió",
        "Taponament",
        "Tòxics",
        "Trombosi",
        "Hipertèrmia",
        "Hiperpotassèmia",
        "Hipormagnessèmia",
        "Hipermagnessèmia",
        "Hipeglicèmia"
    };

    @Transactional
    public IntervencioDetailDto crear(IntervencioCreateDto dto) {
        
        if (dto.edat() == null && dto.mesos() == null && dto.pes() == null) {
            throw new IllegalArgumentException("Cal indicar almenys l'edat, els mesos o el pes del pacient");
        }
        
        if (dto.edat() != null && dto.edat() == 0 && (dto.mesos() == null || dto.mesos() < 1 || dto.mesos() > 11)) {
            throw new IllegalArgumentException("Per a bebès (edat = 0), cal especificar els mesos (1-11)");
        }
        
        if (dto.edat() != null && dto.edat() > 0 && dto.mesos() != null) {
            throw new IllegalArgumentException("No es pot especificar mesos per a nens amb edat superior a 0 anys");
        }
        
        Pacient pacient = pacientRepo.findById(dto.pacientId())
            .orElseThrow(() -> new NotFoundException("Pacient no trobat amb ID: " + dto.pacientId()));
        
        Protocol protocol = protocolRepo.findById(dto.protocolId())
            .orElseThrow(() -> new NotFoundException("Protocol no trobat amb ID: " + dto.protocolId()));

        pacient.setEdat(dto.edat());
        pacient.setMesos(dto.mesos());
        pacient.setPes(dto.pes() != null ? dto.pes().floatValue() : null);
        pacient.setTemperatura(dto.temperatura() != null ? dto.temperatura().floatValue() : null);

        if(pacient.getPes() == null) {
            float estimat = pesCalc.calcular(dto.edat(), dto.mesos());
            pacient.setPes(estimat > 0 ? estimat : null);
        }

        pacient = pacientRepo.save(pacient);

        Intervencio interv = new Intervencio();
        interv.setPacient(pacient);
        interv.setProtocol(protocol);
        interv.setDataHoraInici(LocalDateTime.now());
        interv.setRitmeInicial(dto.ritmeInicial());
        interv.setBox(dto.box());
        interv.setEstat("ACTIVA");
        
        interv = repo.save(interv);
        
        crearCausesReversiblesEstandard(interv);

        IntervencioDetailDto basicDto = mapper.toDetailDto(interv);
        return new IntervencioDetailDto(
            basicDto.intervencioId(),
            basicDto.pacientId(),
            basicDto.pacientNom(),
            basicDto.pacientCognoms(),
            basicDto.protocolId(),
            basicDto.protocolNom(),
            basicDto.edat(),
            basicDto.mesos(),
            basicDto.pes(),
            basicDto.temperatura(),
            basicDto.ritmeInicial(),
            basicDto.box(),
            basicDto.dataHoraInici(),
            basicDto.dataHoraFi(),
            basicDto.ritmeFinal(),
            basicDto.notesFinals(),
            basicDto.cicleActual(),
            java.util.Collections.emptyList(), 
            0,
            0, 
            0  
        );
    }

    private void crearCausesReversiblesEstandard(Intervencio intervencio) {
        for (String nomCausa : CAUSES_REVERSIBLES_ESTANDARD) {
            CausaIntervencio causa = new CausaIntervencio();
            causa.setIntervencio(intervencio);
            causa.setNomCausa(nomCausa);
            causa.setEstat("disponible");
            causaIntervencioRepo.save(causa);
        }
    }

    @Transactional(readOnly = true)
    public IntervencioDetailDto obtenir(Integer id) {
        Intervencio interv = repo.findById(id)
            .orElseThrow(() -> new NotFoundException("Intervenció no trobada amb ID: " + id));
        
        IntervencioDetailDto basicDto = mapper.toDetailDto(interv);
        
        List<Tractament> tractaments = tractamentRepo.findByIntervencio_IntervencioId(id);
        int totalAdrenalina = (int) tractaments.stream()
            .filter(t -> "Adrenalina".equalsIgnoreCase(t.getTipusEsdeveniment()))
            .count();
        int totalAmiodarona = (int) tractaments.stream()
            .filter(t -> "Amiodarona".equalsIgnoreCase(t.getTipusEsdeveniment()))
            .count();
        int totalDescarregues = (int) tractaments.stream()
            .filter(t -> "Descarrega".equalsIgnoreCase(t.getTipusEsdeveniment()))
            .count();
        
        List<TractamentDto> tractamentDtos = tractaments.stream()
            .map(tractamentMapper::toDto)
            .collect(java.util.stream.Collectors.toList());
        
        return new IntervencioDetailDto(
            basicDto.intervencioId(),
            basicDto.pacientId(),
            basicDto.pacientNom(),
            basicDto.pacientCognoms(),
            basicDto.protocolId(),
            basicDto.protocolNom(),
            basicDto.edat(),
            basicDto.mesos(),
            basicDto.pes(),
            basicDto.temperatura(),
            basicDto.ritmeInicial(),
            basicDto.box(),
            basicDto.dataHoraInici(),
            basicDto.dataHoraFi(),
            basicDto.ritmeFinal(),
            basicDto.notesFinals(),
            basicDto.cicleActual(),
            tractamentDtos,
            totalAdrenalina,
            totalAmiodarona,
            totalDescarregues
        );
    }

    @Transactional
    public void registrarEvent(Integer intervId, EventCreateDto dto) {
        Intervencio interv = repo.findById(intervId)
            .orElseThrow(() -> new NotFoundException("Intervenció no trobada amb ID: " + intervId));

        Tractament tractament = new Tractament();
        tractament.setIntervencio(interv);
        tractament.setMedicament(dto.medicament());
        tractament.setDosis(dto.dosis().doubleValue());
        tractament.setHoraEsdeveniment(LocalDateTime.now());
        tractament.setRegistre(dto.registre());
        tractament.setTipusEsdeveniment(dto.tipusEsdeveniment());

        if (dto.pasProtocolId() != null) {
            PasProtocol pasProtocol = pasProtocolRepo.findById(dto.pasProtocolId())
                .orElseThrow(() -> new NotFoundException("Pas de protocol no trobat amb ID: " + dto.pasProtocolId()));
            tractament.setPasProtocol(pasProtocol);
        }

        tractamentRepo.save(tractament);
    }

    @Transactional
    public RegistreIntervencioDto tancarIntervencio(Integer id, TancarIntervencioDto dto) {
        Intervencio intervencio = repo.findById(id)
            .orElseThrow(() -> new NotFoundException("Intervenció no trobada amb ID: " + id));

        if (!"ACTIVA".equals(intervencio.getEstat())) {
            throw new IllegalStateException("L'intervenció ja està tancada");
        }

        if (dto.nomPacient() != null && !dto.nomPacient().trim().isEmpty() &&
            dto.cognomsPacient() != null && !dto.cognomsPacient().trim().isEmpty()) {
            
            Pacient pacient = intervencio.getPacient();
            pacient.setNom(dto.nomPacient().trim());
            pacient.setCognoms(dto.cognomsPacient().trim());
            pacientRepo.save(pacient);
        }

        intervencio.setDataHoraFi(LocalDateTime.now());
        intervencio.setEstat("TANCADA");
        intervencio.setNotesFinals(dto.observacions());
        intervencio.setRitmeFinal(dto.ritmeFinal());
        
        if (dto.participants() != null && !dto.participants().isEmpty()) {
            participantIntervencioRepo.deleteByIntervencioIntervencioId(id);

            for (ParticipantDto participant : dto.participants()) {
                Usuari usuari = usuariRepo.findById(participant.usuariId())
                    .orElseThrow(() -> new NotFoundException("Usuari no trobat amb ID: " + participant.usuariId()));
                
                ParticipantIntervencio pi = new ParticipantIntervencio();
                pi.setIntervencio(intervencio);
                pi.setUsuari(usuari);
                pi.setRolDurantIntervencio(participant.rolDurantIntervencio());
                participantIntervencioRepo.save(pi);
            }
        }
        
        repo.save(intervencio);
        return obtenirRegistreComplet(id);
    }

    @Transactional(readOnly = true)
    public PasProtocolDto obtenirPasActual(Integer intervencioId) {
        Intervencio intervencio = repo.findById(intervencioId)
            .orElseThrow(() -> new NotFoundException("Intervenció no trobada"));

        List<Tractament> tractaments = tractamentRepo.findByIntervencio_IntervencioId(intervencioId);
        
        LocalDateTime ultimCanviProtocol = tractaments.stream()
            .filter(t -> "CANVI_PROTOCOL".equals(t.getTipusEsdeveniment()))
            .map(Tractament::getHoraEsdeveniment)
            .max(LocalDateTime::compareTo)
            .orElse(null);
        
        int ultimCicle = tractaments.stream()
            .filter(t -> t.getPasProtocol() != null)
            .filter(t -> t.getPasProtocol().getProtocol().getProtocolId().equals(intervencio.getProtocol().getProtocolId()))
            .filter(t -> ultimCanviProtocol == null || t.getHoraEsdeveniment().isAfter(ultimCanviProtocol))
            .map(t -> t.getPasProtocol().getNumeroCicle())
            .max(Integer::compareTo)
            .orElse(0);

        return pasProtocolRepo.findByProtocol_ProtocolIdAndNumeroCicle(
            intervencio.getProtocol().getProtocolId(), 
            ultimCicle + 1
        ).map(pas -> {
            
            Double pesDouble = intervencio.getPacient().getPes() != null ? intervencio.getPacient().getPes().doubleValue() : null;
            
            Map<String, Double> dosisCalculades = DosisCalculator.calcularDosis(
                pas.getDosis(), 
                pesDouble
            );
            
            Double descarrega = DosisCalculator.calcularDescarrega(
                pas.getDescarregues(), 
                pesDouble
            );

            PasProtocolDto result = new PasProtocolDto(
                pas.getPasProtocolId(),
                pas.getNumeroCicle(),
                pas.getDescarregues(),
                pas.getDosis(),
                pas.getFarmacs(),
                dosisCalculades,
                descarrega
            );
            return result;
        }).orElse(null);
    }

    @Transactional(readOnly = true)
    public PasProtocolDto obtenirSeguenPas(Integer intervencioId) {
        Intervencio intervencio = repo.findById(intervencioId)
            .orElseThrow(() -> new NotFoundException("Intervenció no trobada"));

        List<Tractament> tractaments = tractamentRepo.findByIntervencio_IntervencioId(intervencioId);
        
        LocalDateTime ultimCanviProtocol = tractaments.stream()
            .filter(t -> "CANVI_PROTOCOL".equals(t.getTipusEsdeveniment()))
            .map(Tractament::getHoraEsdeveniment)
            .max(LocalDateTime::compareTo)
            .orElse(null);
        
        int ultimCicle = tractaments.stream()
            .filter(t -> t.getPasProtocol() != null)
            .filter(t -> t.getPasProtocol().getProtocol().getProtocolId().equals(intervencio.getProtocol().getProtocolId()))
            .filter(t -> ultimCanviProtocol == null || t.getHoraEsdeveniment().isAfter(ultimCanviProtocol))
            .map(t -> t.getPasProtocol().getNumeroCicle())
            .max(Integer::compareTo)
            .orElse(0);

        Optional<PasProtocol> pasOpt = pasProtocolRepo.findByProtocol_ProtocolIdAndNumeroCicle(
            intervencio.getProtocol().getProtocolId(), 
            ultimCicle + 1
        );
        
        if (pasOpt.isEmpty()) {
            List<PasProtocol> passosProtocol = pasProtocolRepo.findByProtocol_ProtocolIdOrderByNumeroCicle(intervencio.getProtocol().getProtocolId());
            return null;
        }
        
        PasProtocol pas = pasOpt.get();
        
        Double pesDouble = intervencio.getPacient().getPes() != null ? intervencio.getPacient().getPes().doubleValue() : null;
        
        Map<String, Double> dosisCalculades = DosisCalculator.calcularDosis(
            pas.getDosis(), 
            pesDouble
        );
        
        Double descarrega = DosisCalculator.calcularDescarrega(
            pas.getDescarregues(), 
            pesDouble
        );

        PasProtocolDto result = new PasProtocolDto(
            pas.getPasProtocolId(),
            pas.getNumeroCicle(),
            pas.getDescarregues(),
            pas.getDosis(),
            pas.getFarmacs(),
            dosisCalculades,
            descarrega
        );
        
        return result;
    }

    @Transactional
    public void registrarAccio(Integer intervencioId, Integer pasProtocolId, 
                              String tipusAccio, Double dosis, String medicament) {
        Intervencio intervencio = repo.findById(intervencioId)
            .orElseThrow(() -> new NotFoundException("Intervenció no trobada"));
            
        PasProtocol pasProtocol = pasProtocolRepo.findById(pasProtocolId)
            .orElseThrow(() -> new NotFoundException("Pas de protocol no trobat"));

        Tractament tractament = new Tractament();
        tractament.setIntervencio(intervencio);
        tractament.setPasProtocol(pasProtocol);
        tractament.setTipusEsdeveniment(tipusAccio);
        tractament.setDosis(dosis);
        tractament.setMedicament(medicament);
        tractament.setHoraEsdeveniment(LocalDateTime.now());
        
        tractamentRepo.save(tractament);
    }

    @Transactional(readOnly = true)
    public RegistreIntervencioDto obtenirRegistreComplet(Integer id) {
        Intervencio intervencio = repo.findById(id)
            .orElseThrow(() -> new NotFoundException("Intervenció no trobada"));

        List<Tractament> tractaments = tractamentRepo.findByIntervencio_IntervencioId(id);
        
        Map<Integer, List<Tractament>> tractamentsPerCicle = tractaments.stream()
            .filter(t -> t.getPasProtocol() != null) 
            .collect(Collectors.groupingBy(t -> t.getPasProtocol().getNumeroCicle()));

        List<RegistreIntervencioDto.RegistrePasDto> registrePassos = tractamentsPerCicle.entrySet().stream()
            .map(entry -> {
                return new RegistreIntervencioDto.RegistrePasDto(
                    entry.getKey(),
                    intervencio.getProtocol().getNom(), 
                    entry.getValue().get(0).getHoraEsdeveniment()
                );
            })
            .collect(Collectors.toList());

        List<ParticipantDto> participants = participantIntervencioRepo.findByIntervencioIntervencioId(id)
            .stream()
            .map(pi -> new ParticipantDto(
                pi.getUsuari().getUsuariId(),
                pi.getRolDurantIntervencio()
            ))
            .collect(Collectors.toList());

        List<CausaIntervencioDto> causesReversibles = causaIntervencioRepo.findByIntervencio_IntervencioId(id)
            .stream()
            .filter(causa -> "disponible".equals(causa.getEstat())) 
            .map(causa -> new CausaIntervencioDto(
                causa.getCausaIntervencioId(),
                causa.getIntervencio().getIntervencioId(),
                causa.getNomCausa(),
                causa.getEstat()
            ))
            .collect(Collectors.toList());

        return new RegistreIntervencioDto(
            intervencio.getIntervencioId(),
            intervencio.getProtocol().getNom(),
            intervencio.getDataHoraInici(),
            intervencio.getDataHoraFi(),
            participants,
            intervencio.getNotesFinals(),
            registrePassos,
            tractaments.stream()
                .map(tractamentMapper::toDto)
                .collect(Collectors.toList()),
            causesReversibles
        );
    }

    @Transactional(readOnly = true)
    public List<IntervencioResumDto> llista() {
        return repo.findByEstat("TANCADA").stream()
            .map(mapper::toResumDto)
            .collect(Collectors.toList());
    }

    @Transactional(readOnly = true)
    public List<IntervencioResumDto> llistaActives() {
        return repo.findByEstat("ACTIVA").stream()
            .map(mapper::toResumDto)
            .collect(Collectors.toList());
    }

    @Transactional
    public void eliminarIntervencio(Integer id) {
        if (!repo.existsById(id)) {
            throw new NotFoundException("Intervenció no trobada amb ID: " + id);
        }
        participantIntervencioRepo.deleteByIntervencioIntervencioId(id);
        repo.deleteById(id);
    }

    @Transactional
    public IntervencioDetailDto canviarProtocol(Integer intervencioId, Integer nouProtocolId) {
        Intervencio intervencio = repo.findById(intervencioId)
            .orElseThrow(() -> new NotFoundException("Intervenció no trobada"));
        
        if (!"ACTIVA".equals(intervencio.getEstat())) {
            throw new IllegalStateException("No es pot canviar el protocol d'una intervenció tancada");
        }
        
        Protocol nouProtocol = protocolRepo.findById(nouProtocolId)
            .orElseThrow(() -> new NotFoundException("Protocol no trobat amb ID: " + nouProtocolId));
        
        intervencio.setProtocol(nouProtocol);
        
        repo.save(intervencio);
        
        PasProtocol primerPasNouProtocol = pasProtocolRepo.findByProtocol_ProtocolIdAndNumeroCicle(nouProtocolId, 1)
            .orElseThrow(() -> new NotFoundException("No s'ha trobat el primer pas del protocol " + nouProtocolId));
        
        Tractament canviProtocol = new Tractament();
        canviProtocol.setIntervencio(intervencio);
        canviProtocol.setTipusEsdeveniment("CANVI_PROTOCOL");
        canviProtocol.setMedicament("SISTEMA");
        canviProtocol.setDosis(0.0);
        canviProtocol.setPasProtocol(primerPasNouProtocol);
        
        String ritmeMessage;
        if (nouProtocolId == 1) {
            ritmeMessage = "Canvi al protocol: Ritme desfibril·lable";
        } else if (nouProtocolId == 2) {
            ritmeMessage = "Canvi al protocol: Ritme no desfibril·lable";
        } else {
            ritmeMessage = "Canvi al protocol: " + nouProtocol.getNom();
        }
        
        canviProtocol.setRegistre(ritmeMessage);
        canviProtocol.setHoraEsdeveniment(LocalDateTime.now());
        
        tractamentRepo.save(canviProtocol);
        
        List<Tractament> tractaments = tractamentRepo.findByIntervencio_IntervencioId(intervencioId);
        int totalAdrenalina = (int) tractaments.stream()
            .filter(t -> "Adrenalina".equalsIgnoreCase(t.getTipusEsdeveniment()))
            .count();
        int totalAmiodarona = (int) tractaments.stream()
            .filter(t -> "Amiodarona".equalsIgnoreCase(t.getTipusEsdeveniment()))
            .count();
        int totalDescarregues = (int) tractaments.stream()
            .filter(t -> "Descarrega".equalsIgnoreCase(t.getTipusEsdeveniment()))
            .count();
        
        List<TractamentDto> tractamentDtos = tractaments.stream()
            .map(tractamentMapper::toDto)
            .collect(java.util.stream.Collectors.toList());
        
        IntervencioDetailDto basicDto = mapper.toDetailDto(intervencio);
        return new IntervencioDetailDto(
            basicDto.intervencioId(),
            basicDto.pacientId(),
            basicDto.pacientNom(),
            basicDto.pacientCognoms(),
            basicDto.protocolId(),
            basicDto.protocolNom(),
            basicDto.edat(),
            basicDto.mesos(),
            basicDto.pes(),
            basicDto.temperatura(),
            basicDto.ritmeInicial(),
            basicDto.box(),
            basicDto.dataHoraInici(),
            basicDto.dataHoraFi(),
            basicDto.ritmeFinal(),
            basicDto.notesFinals(),
            basicDto.cicleActual(),
            tractamentDtos,
            totalAdrenalina,
            totalAmiodarona,
            totalDescarregues
        );
    }

    @Transactional
    public void actualitzarDadesAdicionals(Integer id, TancarIntervencioDto dto) {
        Intervencio intervencio = repo.findById(id)
            .orElseThrow(() -> new NotFoundException("Intervenció no trobada amb ID: " + id));

        if (dto.nomPacient() != null && !dto.nomPacient().trim().isEmpty() &&
            dto.cognomsPacient() != null && !dto.cognomsPacient().trim().isEmpty()) {
            
            Pacient pacient = intervencio.getPacient();
            pacient.setNom(dto.nomPacient().trim());
            pacient.setCognoms(dto.cognomsPacient().trim());
            pacientRepo.save(pacient);
        }

        if (dto.observacions() != null && !dto.observacions().trim().isEmpty()) {
            intervencio.setNotesFinals(dto.observacions().trim());
        }
        
        if (dto.participants() != null && !dto.participants().isEmpty()) {
            participantIntervencioRepo.deleteByIntervencioIntervencioId(id);

            for (ParticipantDto participant : dto.participants()) {
                Usuari usuari = usuariRepo.findById(participant.usuariId())
                    .orElseThrow(() -> new NotFoundException("Usuari no trobat amb ID: " + participant.usuariId()));
                
                ParticipantIntervencio pi = new ParticipantIntervencio();
                pi.setIntervencio(intervencio);
                pi.setUsuari(usuari);
                pi.setRolDurantIntervencio(participant.rolDurantIntervencio());
                participantIntervencioRepo.save(pi);
            }
        }
        
        repo.save(intervencio);
    }
}
