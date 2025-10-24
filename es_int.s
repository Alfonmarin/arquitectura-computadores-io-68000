* |================================================================================|
* |                                                                                | 
* |                          ARQUITECTURA DE COMPUTADORES                          |
* |                          ~ PROYECTO ENTRADA-SALIDA ~                           |                         
* |                                   ~ 20/05/2024 ~                               |
* |                          "Alejandro Becerra Tapia, 210347."                    |
* |                             "Alfonso Marín Mite, 210253."                      |
* |                                                                                |
* |================================================================================|


* Tabla de Vectores de Interrupcion

        ORG     $0
        DC.L    $8000           * Posicion de la Pila
        DC.L    INICIO          * Posicion del PC




* |                      Tabla de Registros de Duart                               |


        ORG     $400

*Linea A

MR1A            EQU     $effc01       	* De modo A (Linea A)
MR2A            EQU     $effc01       	* De modo A (Linea A)
SRA             EQU     $effc03       	* De estado A (lectura)
CSRA            EQU     $effc03       	* De seleccion de reloj A (escritura)
CRA             EQU     $effc05       	* De control A (escritura) y Sin Acceso
RBA             EQU     $effc07       	* Buffer recepcion A  (lectura)
TBA             EQU     $effc07       	* Buffer de transmision A (escritura)
ACR             EQU	$effc09	      	* De control auxiliar
ISR             EQU     $effc0B       	* De estado de interrupcion A (lectura)
IMR             EQU     $effc0B       	* De mascara de interrupcion A (escritura)

* Linea B

MR1B	        EQU     $effc11		* De modo B (Linea B)
MR2B	        EQU     $effc11		* De modo B (Linea B)
SRB 	        EQU	$effc13		* De estado B (lectura)
CSRB	        EQU	$effc13		* De seleccion de reloj B (escritura)
CRB             EQU     $effc15		* De control B (escritura)
TBB 	        EQU 	$effc17		* Buffer de transmision B (escritura)
RBB             EQU     $effc17		* Buffer de recepcion B (lesctura)

* Ambas Lineas

IVR	        EQU	$effc19		* De vector de interrupcion (escritura y lectura)
*               EQU     $effc1b         * Sin Implementar x2
*               EQU     $effc1d         * Sin Implementar x2
*               EQU     $effc1F         * Sin Implementar x2

* Registro de Estado de Interrupcion, pagina 47 manual 1.1
TXRDYA	        EQU	0
RXRDYA	        EQU	1
TXRDYB	        EQU	4
RXRDYB	        EQU	5

IMRC            DS.B    1       * Aqui guardamos la copia del IMR
                                * Necesaria porque IMR no se puede 
                                * leer. Pg. 67 manual 1.1



* |                             Datos y Variables                                  |

PORT_RA	        EQU	0
PORT_RB	        EQU	1
PORT_TA	        EQU	2
PORT_TB	        EQU	3

* Datos Buffer Circular
BUFSZ	        EQU	2001

* Zona de Buffers
BUF_RA          DS.B    BUFSZ   * Buffer de Recepcion A
BUF_RB          DS.B    BUFSZ   * Buffer de Recepcion B
BUF_TA          DS.B    BUFSZ   * Buffer de Transmision A
BUF_TB          DS.B    BUFSZ   * Buffer de Transmision B
FINBUFTB        DS.B    1       * Fin de la Zona de Buffers

* Zona de Punteros
PTR_RAI		DC.L	1	* Puntero de Insercion
PTR_RAX		DC.L	1	* Puntero de Extraccion 

PTR_RBI		DC.L	1	* Puntero de Insercion
PTR_RBX		DC.L	1	* Puntero de Extraccion 

PTR_TAI		DC.L	1	* Puntero de Insercion
PTR_TAX		DC.L	1	* Puntero de Extraccion 

PTR_TBI		DC.L	1	* Puntero de Insercion
PTR_TBX		DC.L	1	* Puntero de Extraccion 


* |                            Subrutina RTI                                       |


RTI:		MOVEM.L D0-D1,-(A7)
	BUCLE1:	MOVE.B	ISR,D1
			AND.B 	IMRC,D1
			BTST	#1,D1	* Recepción línea A (copia a Z el opuesto del bit)
			BNE		RXLA	* Si bit=1, Z=0, BNE salta si Z=0
			BTST	#5,D1	* Recepción línea B
			BNE		RXLB
			BTST	#0,D1	* Transmisión línea A1
			BNE 	TXLA
			BTST 	#4,D1	* Transmisión línea BEQ
			BNE		TXLB
			BRA		FINRTI
			
	RXLA:	MOVE.B	RBA,D1
			MOVE.L 	#0,D0
			BSR		ESCCAR	* Copia el caracter recibido al buffer interno de ScanA
			CMP.L 	#-1,D0	* Miramos si el buffer está lleno
			BEQ		FINRTI
			BRA		BUCLE1
			RTE
			
	RXLB:	MOVE.B	RBB,D1
			MOVE.L 	#1,D0
			BSR		ESCCAR	* Copia el caracter recibido al buffer interno de ScanB
			CMP.L 	#-1,D0	* Miramos si el buffer está lleno
			BEQ		FINRTI
			BRA		BUCLE1
			
	TXLA:	MOVE.L 	#2,D0
			BSR		LEECAR
			CMP.L	#-1,D0	* Buffer vacío, paramos
			BEQ		INHA
			MOVE.B	D0,TBA
			BRA		BUCLE1
			
	INHA:	BCLR	#0,IMRC
			MOVE.B 	IMRC,IMR
			BRA		BUCLE1
			
	TXLB:	MOVE.L 	#3,D0
			BSR		LEECAR
			CMP.L	#-1,D0	* Buffer vacío, paramos
			BEQ		INHB
			MOVE.B	D0,TBB
			BRA		BUCLE1
			
	INHB:	BCLR	#4,IMRC
			MOVE.B 	IMRC,IMR
			BRA		BUCLE1
			
	FINRTI:	MOVEM.L (A7)+,D0-D1			
			RTE



* |                           Subrutina INIT                                       |

INIT:   * PAGINA 44+ del Manual. Empezando por la Linea A
        * Primero reiniciamos el puntero de Control A:
        MOVE.B  #%00010000,CRA		
        * Queremos que cada puerto tenga 8 bits
        MOVE.B  #%00000011,MR1A		
        * Desactivamos el ECO
        MOVE.B  #%00000000,MR2A		
        * Velocidad = 38400 bps.
        MOVE.B  #%11001100,CSRA         
        * Full Duplex, transmision y recepcion activados.  
        MOVE.B  #%00000101,CRA		

        * Linea B

        * Primero reiniciamos el puntero de Control B:
        MOVE.B  #%00010000,CRB		
        * Queremos que cada puerto tenga 8 bits       
        MOVE.B  #%00000011,MR1B
        * Desactivamos el ECO  
        MOVE.B  #%00000000,MR2B	
        * Velocidad = 38400 bps.	
        MOVE.B  #%11001100,CSRB
        * Full Duplex, transmision y recepcion activados. 
        MOVE.B  #%00000101,CRB

        * Ambas Lineas (Comunes)
        * Velocidad = 38400 bps
        MOVE.B  #%00000000,ACR         

        * Interruption Handling
        MOVE.B  #%00100010,IMRC	
        MOVE.B  IMRC,IMR		
        MOVE.B  #$40,IVR		* Vector de Interrupciones

        * Apuntamos al inicio de cada buffer
	MOVE.L	#BUF_RA,PTR_RAI		* Puntero de Insercion
	MOVE.L	#BUF_RA,PTR_RAX		* Puntero de Extraccion

	MOVE.L	#BUF_RB,PTR_RBI	        * Puntero de Insercion
	MOVE.L	#BUF_RB,PTR_RBX	        * Puntero de Extraccion

	MOVE.L	#BUF_TA,PTR_TAI	        * Puntero de Insercion
	MOVE.L	#BUF_TA,PTR_TAX	        * Puntero de Extraccion

	MOVE.L	#BUF_TB,PTR_TBI	        * Puntero de Insercion
	MOVE.L	#BUF_TB,PTR_TBX	        * Puntero de Extraccion
	
        * Errores para pruebas
	* MOVE.L	#ERRORSPC,PTR_ERRI      * Puntero de Insercion de Errores

        MOVE.L  #RTI,$100               * Almacenamos la direccion de RTI en 0x100
        
        RTS



* |                                  AUXILIARES                                    |

BUFSEL: AND.L	#3,D0           * Aplicamos una máscara para filtrar bits innecesarios
* SEL_RA:
        CMP.B   #PORT_RA,D0     * Comprobamos si el buffer es 0b00 (PORT_RA)
                BNE SEL_RB      * Si no es correcto, pasamos al siguiente buffer
        LEA BUF_RA,A0           * Cargamos la direccion del Buffer
        MOVE.L PTR_RAX,A1       * Cargamos el puntero de extraccion
        MOVE.L PTR_RAI,A2       * Cargamos el puntero de insercion
        LEA BUF_RB,A3           * Cargamos la direccion en la que termina el buffer
        LEA PTR_RAX,A4          * Cargamos la direccion de la variable del puntero de Extraccion
        LEA PTR_RAI,A5          * Cargamos la direccion de la variable del puntero de Insercion
                BRA FINSEL
        * END
SEL_RB: CMP.B   #PORT_RB,D0     * Comprobamos si el buffer es 0b01 (PORT_RB)
                BNE SEL_TA   
        LEA BUF_RB,A0           * Cargamos la direccion del Buffer
        MOVE.L PTR_RBX,A1       * Cargamos el puntero de extraccion
        MOVE.L PTR_RBI,A2       * Cargamos el puntero de insercion
        LEA BUF_TA,A3           * Cargamos la direccion en la que termina el buffer
        LEA PTR_RBX,A4          * Cargamos la direccion de la variable del puntero de Extraccion
        LEA PTR_RBI,A5          * Cargamos la direccion de la variable del puntero de Insercion   
                BRA FINSEL
        * END
SEL_TA: CMP.B   #PORT_TA,D0     * buffer == 0b10 (PORT_TA)?
                BNE SEL_TB      
        LEA BUF_TA,A0           * Cargamos la direccion del Buffer
        MOVE.L PTR_TAX,A1       * Cargamos el puntero de extraccion
        MOVE.L PTR_TAI,A2       * Cargamos el puntero de insercion
        LEA BUF_TB,A3           * Cargamos la direccion en la que termina el buffer
        LEA PTR_TAX,A4          * Cargamos la direccion de la variable del puntero de Extraccion
        LEA PTR_TAI,A5          * Cargamos la direccion de la variable del puntero de Insercion
                BRA FINSEL
        * END
        * Llegados a este punto, sabemos que tiene que ser el buffer de tranmision B
SEL_TB: LEA BUF_TB,A0           * Cargamos la direccion del Buffer
        MOVE.L PTR_TBX,A1       * Cargamos el puntero de extraccion
        MOVE.L PTR_TBI,A2       * Cargamos el puntero de insercion
        LEA FINBUFTB,A3         * Cargamos la direccion en la que termina el buffer
        LEA PTR_TBX,A4          * Cargamos la direccion de la variable del puntero de Extraccion
        LEA PTR_TBI,A5          * Cargamos la direccion de la variable del puntero de Insercion
        * END
FINSEL:	RTS



* |                              SUBRUTINA SCAN                                    |

SCAN:           LINK  A6,#0     	* Inicializamos marco de pila
                MOVE.L #0,A1             * Reset de los registros utilizados
                AND.L #0,D0
                AND.L #0,D1             
                AND.L #0,D2
                AND.L #0,D3
                AND.L #0,D4
                MOVE.L 8(A6),A1         * Direccion del Buffer en el que se devuelven
                                        * los caracteres leidos
                MOVE.W 12(A6),D2        * Descriptor del buffer
                MOVE.W 14(A6),D3        * Maximo de caracteres a leer
                MOVE.L #PORT_RB,D4      * Por defecto, asumimos que va a RA
                CMPI.W #1,D2            * Comprobamos si es RB
                        BEQ SIG_SC
                AND.L #0,D4             * Reset de D4 por si acaso, ya no se ni que cojones estoy haciendo
                MOVE.L #PORT_RA,D4      * Asumimos que es RB
                CMPI.W #0,D2            * Comprobamos si es RB
                        BEQ SIG_SC
                MOVE.L #$FFFFFFFF,D0    * Descriptor erroneo
                        BRA SCAN_END
SIG_SC:         AND.L #0,D5
                CMPI.W #0,D3            * Queremos leer 0 bytes
                        BEQ SCAN_SAL    * nos vamos directamente

SCAN_BUC:       MOVE.L D4,D0            * Insertamos el Descriptor de Buffer
                        BSR LEECAR      * Leemos caracter
                CMPI.L #$FFFFFFFF,D0    * ERROR: Buffer vacio
                        BEQ SCAN_SAL    * Terminamos: Si el buffer esta vacio no 
                                        * Perdemos mas el tiempo
                MOVE.B D0,(A1)+         * Escribimos el caracter leido en el buffer
                ADDI.W #1,D5            * Incrementamos el contador
                CMP.W D5,D3             * Hemos leido todos los caracteres?
                        BNE SCAN_BUC    
SCAN_SAL:       MOVE.L D5,D0            * Actualizamos D0 con el valor apropiado
SCAN_END:       UNLK    A6
                RTS
                


* |                                SUBRUTINA PRINT                                 |

PRINT:          LINK    A6,#0   	        * Inicializamos marco de pila
                MOVE.L #0,A1                    * Reset de los registros utilizados
                AND.L #0,D0
                AND.L #0,D1             
                AND.L #0,D2
                AND.L #0,D3
                AND.L #0,D4
                AND.L #0,D5                     * Contador de caracteres
                MOVE.L 8(A6),A1                 * Cargamos el buffer
                MOVE.W 12(A6),D2                * Cargamos el Descriptor
                MOVE.W 14(A6),D3                * Cargamos el tamaño
                MOVE.L #PORT_TA,D4              * Por defecto Asumimos TA
                CMPI.W #0,D2                    * Comprobamos si es TA
                        BEQ PRNT_BUC            * Pasamos al bucle de transmision
                AND.L #0,D4                     * Reset de D4, a ver si esto hace algo
                MOVE.L #PORT_TB,D4              * Asumimos TB
                CMPI.W #1,D2                    * Comprobamos si es TB
                        BEQ PRNT_BUC
                MOVE.L #$FFFFFFFF,D0            * Descriptor incorrecto
                        BRA PRNT_END

PRNT_BUC:       CMPI.W #0,D3                    * Si quedan por transmitir 0 bytes, 
                        BEQ PRNT_INT            * Salimos del bucle de transmision
                MOVE.L D4,D0                    * Cargamos el descriptor
                MOVE.B (A1),D1                 * Cargamos el caracter a transmitir
                        BSR ESCCAR              * Escribimos el caracter
                CMPI.L #$FFFFFFFF,D0            * ERROR: El buffer está lleno
                        BEQ PRNT_SAL            * Terminamos
                ADD.L #1,A1                     * Incrementamos el A1 solo si no explota
                ADDI.W #1,D5                    * Incrementamos el contador
                SUBI.L #1,D3                    * Decrementamos cantidad por transmitir
                        BRA PRNT_BUC
                * Fin del Bucle

                * Zona de Interrupciones
                * Dado que en la RTI cambiamos los bits del IMR
                * para evitar redundancia y los problemas que 
                * Conllevaria, lo que debemos hacer aqui es 
                * actualizarlos cada vez que se vaya a transmitir algo.
                * Para evitar problemas, debemos asegurarnos de que no surge
                * ningun tipo de interrupcion en este momento, ya que esto
                * dispararia la RTI y podria inhibir un bit, provocando una 
                * condicion de carrera que impediria la correcta transmision
                * de caracteres.
PRNT_INT:       AND.L #0,D6                     * Reset de D6
                MOVE.W SR,D6                    * Salvaguardado de Registro de Estado
                MOVE.W #$2700,SR                * Inhibimos interrupciones
                CMPI.L #0,D2                    * Comprobamos el puerto
                        BEQ PRNT_TA
                * No hace falta comprobar el descriptor del puerto b
                * porque llegado este punto, por las comprobaciones al 
                * principio de la subrutina, hubiera devuelto 0xFFFFFFFF
                BSET #TXRDYB,IMRC
                        BRA PRNT_ACT
PRNT_TA:        BSET #TXRDYA,IMRC
PRNT_ACT:       MOVE.B IMRC,IMR                 * Actualizamos la mascara de interrupcion
                                                * para tener en cuenta las interrupciones 
                                                * por transmision
                MOVE.W D6,SR                    * Restauramos las interrupciones
                * FIN DE ZONA DE INTERRUPCIONES
PRNT_SAL:       MOVE.L D5,D0
PRNT_END:       UNLK    A6
                RTS



BUFFER: DS.B 2100 * Buffer para lectura y escritura de caracteres
PARDIR: DC.L 0 * Direcci´on que se pasa como par´ametro
PARTAM: DC.W 0 * Tama~no que se pasa como par´ametro
CONTC: DC.W 0 * Contador de caracteres a imprimir
DESA: EQU 0 * Descriptor l´ınea A
DESB: EQU 1 * Descriptor l´ınea B
TAMBS: EQU 1 * Tama~no de bloque para SCAN
TAMBP: EQU 1 * Tama~no de bloque para PRINT

PRUEBA: DC.B 'HolaMundo1234HolaMundo1234HolaMundo1234'
        DC.B 'HolaMundo1234HolaMundo1234HolaMundo1234'
        DC.B 0x0D

* Manejadores de excepciones
INICIO: MOVE.L #BUS_ERROR,8 * Bus error handler
		MOVE.L #ADDRESS_ER,12 * Address error handler
		MOVE.L #ILLEGAL_IN,16 * Illegal instruction handler
		MOVE.L #PRIV_VIOLT,32 * Privilege violation handler
		MOVE.L #ILLEGAL_IN,40 * Illegal instruction handler
		MOVE.L #ILLEGAL_IN,44 * Illegal instruction handler
	
		BSR INIT
		MOVE.W #$2000,SR * Permite interrupciones

BUCPR:  MOVE.W #TAMBS,PARTAM * Inicializa par´ametro de tama~no
	    MOVE.L #BUFFER,PARDIR * Par´ametro BUFFER = comienzo del buffer
OTRAL:  MOVE.W PARTAM,-(A7) * Tama~no de bloque
	    MOVE.W #DESA,-(A7) * Puerto A
		MOVE.L PARDIR,-(A7) * Direcci´on de lectura
ESPL: 	BSR SCAN
		ADD.L #8,A7 * Restablece la pila
		ADD.L D0,PARDIR * Calcula la nueva direcci´on de lectura
		SUB.W D0,PARTAM * Actualiza el n´umero de caracteres le´ıdos
		BNE OTRAL * Si no se han le´ıdo todas los caracteres
				  * del bloque se vuelve a leer

		MOVE.W #TAMBS,CONTC * Inicializa contador de caracteres a imprimir
		MOVE.L #BUFFER,PARDIR * Par´ametro BUFFER = comienzo del buffer
OTRAE:  MOVE.W #TAMBP,PARTAM * Tama~no de escritura = Tama~no de bloque
ESPE:   MOVE.W PARTAM,-(A7) * Tama~no de escritura
		MOVE.W #DESB,-(A7) * Puerto B
		MOVE.L PARDIR,-(A7) * Direcci´on de escritura
		PEA PRUEBA
                BSR PRINT
		ADD.L #8,A7 * Restablece la pila
		ADD.L D0,PARDIR * Calcula la nueva direcci´on del buffer
		SUB.W D0,CONTC * Actualiza el contador de caracteres
		BEQ SALIR * Si no quedan caracteres se acaba
		SUB.W D0,PARTAM * Actualiza el tama~no de escritura
		BNE ESPE * Si no se ha escrito todo el bloque se insiste
		CMP.W #TAMBP,CONTC * Si el no de caracteres que quedan es menor que
						   * el tama~no establecido se imprime ese n´umero
		BHI OTRAE * Siguiente bloque
		MOVE.W CONTC,PARTAM
		BRA ESPE * Siguiente bloque

SALIR:  BRA BUCPR


BUS_ERROR:      BRA FIN_PRG * Al no tener una alternativa clara
ADDRESS_ER:     BRA FIN_PRG
ILLEGAL_IN:     BRA FIN_PRG
PRIV_VIOLT:     BRA FIN_PRG

FIN_PRG: * Final del Flujo de Ejecucion del Programa
        BREAK * Rompemos el emulador
        NOP   * LLENAMOS DE NOP
        NOP   * LLENAMOS DE NOP
        NOP   * LLENAMOS DE NOP
        NOP   * LLENAMOS DE NOP
        NOP   * LLENAMOS DE NOP

INCLUDE bib_aux.s