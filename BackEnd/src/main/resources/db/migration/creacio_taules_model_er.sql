CREATE TABLE usuari (
    usuari_id SERIAL PRIMARY KEY,
    nom VARCHAR(50) NOT NULL,
    cognoms VARCHAR(50) NOT NULL,
    rol VARCHAR(50) NOT NULL,
    correu VARCHAR(100) NOT NULL,
    contrasenya_hash VARCHAR(200) NOT NULL
);

CREATE TABLE pacient (
    pacient_id SERIAL PRIMARY KEY,
    nom VARCHAR(50),
    cognoms VARCHAR(50),
    edat INTEGER,
    pes REAL,
    temperatura REAL,
    mesos INTEGER
);

CREATE TABLE protocol (
    protocol_id SERIAL PRIMARY KEY,
    nom VARCHAR(100) NOT NULL,
    descripcio TEXT,
    interval_minuts INTEGER NOT NULL
);

CREATE TABLE pas_protocol (
    pas_protocol_id SERIAL PRIMARY KEY,
    protocol_id INTEGER NOT NULL,
    numero_cicle INTEGER NOT NULL,
    descarregues TEXT,
    dosis TEXT,
    farmacs TEXT,
    CONSTRAINT pas_protocol_protocol_fk FOREIGN KEY (protocol_id) REFERENCES protocol (protocol_id)
);

CREATE TABLE intervencio (
    intervencio_id SERIAL PRIMARY KEY,
    pacient_id INTEGER NOT NULL,
    protocol_id INTEGER NOT NULL,
    data_hora_inici TIMESTAMP NOT NULL,
    data_hora_fi TIMESTAMP,
    ritme_inicial VARCHAR(50),
    ritme_final VARCHAR(50),
    box VARCHAR(20),
    estat VARCHAR(50),
    notes_finals TEXT,
    CONSTRAINT intervencio_pacient_fk FOREIGN KEY (pacient_id) REFERENCES pacient (pacient_id),
    CONSTRAINT intervencio_protocol_fk FOREIGN KEY (protocol_id) REFERENCES protocol (protocol_id)
);

CREATE TABLE tractament (
    tractament_id SERIAL PRIMARY KEY,
    intervencio_id INTEGER NOT NULL,
    pas_protocol_id INTEGER,
    hora_esdeveniment TIMESTAMP NOT NULL,
    tipus_esdeveniment VARCHAR(50),
    dosis DOUBLE PRECISION,
    medicament VARCHAR(50),
    registre TEXT,
    CONSTRAINT tractament_intervencio_fk FOREIGN KEY (intervencio_id) REFERENCES intervencio (intervencio_id),
    CONSTRAINT tractament_pas_protocol_fk FOREIGN KEY (pas_protocol_id) REFERENCES pas_protocol (pas_protocol_id)
);

CREATE TABLE causaintervencio (
    causa_intervencio_id SERIAL PRIMARY KEY,
    intervencio_id INTEGER NOT NULL,
    nom_causa VARCHAR(100),
    estat VARCHAR(50),
    CONSTRAINT causaintervencio_intervencio_fk FOREIGN KEY (intervencio_id) REFERENCES intervencio (intervencio_id)
);

CREATE TABLE participantintervencio (
    intervencio_id INTEGER NOT NULL,
    usuari_id INTEGER NOT NULL,
    rol_durant_intervencio VARCHAR(50),
    PRIMARY KEY (intervencio_id, usuari_id),
    CONSTRAINT participantintervencio_intervencio_fk FOREIGN KEY (intervencio_id) REFERENCES intervencio (intervencio_id),
    CONSTRAINT participantintervencio_usuari_fk FOREIGN KEY (usuari_id) REFERENCES usuari (usuari_id)
); 