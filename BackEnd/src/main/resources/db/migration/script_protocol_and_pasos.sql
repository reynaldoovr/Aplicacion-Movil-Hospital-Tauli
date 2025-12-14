INSERT INTO protocol(nom, descripcio, interval_minuts) 
VALUES ('Ritme desfibril·lable', 'Protocol de parada cardíaca per a ritmes desfibril·lables', 2),
       ('Ritme no desfibril·lable', 'Protocol de parada cardíaca per a ritmes no desfibril·lables', 2);

INSERT INTO pas_protocol(protocol_id, numero_cicle, descarregues, dosis, farmacs) 
VALUES (1,1,'Descarrega: 4J/kg',NULL,NULL),
       (1,2,'Descarrega: 4J/kg',NULL,NULL),
       (1,3,'Descarrega: 4J/kg','Adrenalina: 0,1 ml/kg (màxim 10ml)\nAmiodarona: 5 mg/kg (màxim 300mg)','Adrenalina 1:10.000\nAmiodarona'),
       (1,4,'Descarrega: 4J/kg',NULL,NULL),
       (1,5,'Descarrega: 4J/kg','Adrenalina: 0,1 ml/kg (màxim 10ml)\nAmiodarona: 5 mg/kg (màxim 150mg)','Adrenalina 1:10.000\nAmiodarona'),
       (1,6,'Descarrega: 6J/kg',NULL,NULL),
       (1,7,'Descarrega: 6J/kg','Adrenalina: 0,1 ml/kg (màxim 10ml)','Adrenalina 1:10.000'),
       (1,8,'Descarrega: 8J/kg',NULL,NULL),
       (1,9,'Descarrega: 8J/kg','Adrenalina: 0,1 ml/kg (màxim 10ml)','Adrenalina 1:10.000'),
       (1,10,'Descarrega: 8J/kg',NULL,NULL),
       (1,11,'Descarrega: 8J/kg','Adrenalina: 0,1 ml/kg (màxim 10ml)','Adrenalina 1:10.000');

INSERT INTO pas_protocol(protocol_id, numero_cicle, descarregues, dosis, farmacs) 
VALUES (2,1,NULL,'Adrenalina: 0,1 ml/kg (màxim 10ml)','Adrenalina 1:10.000'),
       (2,2,NULL,NULL,NULL),
       (2,3,NULL,'Adrenalina: 0,1 ml/kg (màxim 10ml)','Adrenalina 1:10.000'),
       (2,4,NULL,NULL,NULL),
       (2,5,NULL,'Adrenalina: 0,1 ml/kg (màxim 10ml)','Adrenalina 1:10.000'),
       (2,6,NULL,NULL,NULL),
       (2,7,NULL,'Adrenalina: 0,1 ml/kg (màxim 10ml)','Adrenalina 1:10.000'),
       (2,8,NULL,NULL,NULL),
       (2,9,NULL,'Adrenalina: 0,1 ml/kg (màxim 10ml)','Adrenalina 1:10.000'),
       (2,10,NULL,NULL,NULL),
       (2,11,NULL,'Adrenalina: 0,1 ml/kg (màxim 10ml)','Adrenalina 1:10.000'); 