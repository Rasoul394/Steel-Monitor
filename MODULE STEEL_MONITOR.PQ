MODULE STEEL_MONITOR;
SYSTEM;
    TERM: /TY;

PROBLEM;
    SPC TERM DATION INOUT ALPHIC CONTROL(ALL);
    SPC RANF ENTRY (FIXED(31) IDENT, FIXED(31) IDENT) RETURNS (FLOAT(23)) GLOBAL;

    /* Industrial Data Structure */
    TYPE MELDUNG STRUCT(/ UHRZEIT CLOCK, STATUS CHAR(15) /);
    DCL RING_BUF(15) MELDUNG;
    DCL WRITE_PTR FIXED INIT(1);
    
    /* Semaphores for Industrial Interlocks */
    DCL (FULL_SLOTS, EMPTY_SLOTS, BUF_LOCK, TERM_LOCK) SEMA PRESET(0, 15, 1, 1);
    DCL INITIALIZED BIT(1) INIT('1'B);

    SPC (TEMP_SENSOR, PRESS_SENSOR, HMI_DISPLAY) TASK;
    #INCLUDE VT100.PQ;

    /* Initialization Procedure */
    INIT_SYSTEM: PROC;
        IF INITIALIZED THEN
            INITIALIZED = '0'B;
            ACTIVATE HMI_DISPLAY;
        FIN;
    END;

    /* Reentrant Logging Procedure for Parallel Sensors */
    LOG_EVENT: PROC (NEW_EV MELDUNG, SENSOR_ID CHAR(15)) REENT GLOBAL;
        REQUEST EMPTY_SLOTS;
        REQUEST BUF_LOCK;

        RING_BUF(WRITE_PTR) = NEW_EV;
        
        /* Circular Logic using IF */
        WRITE_PTR = WRITE_PTR + 1;
        IF WRITE_PTR > 15 THEN WRITE_PTR = 1; FIN;

        RELEASE BUF_LOCK;
        RELEASE FULL_SLOTS;

        /* Operator Alert at Line 20 */
        REQUEST TERM_LOCK;
        CALL GOTOXY(1, 20);
        PUT 'ALERT: ', SENSOR_ID, ' SIGNAL LOGGED.' TO TERM BY A, A, A, SKIP;
        RELEASE TERM_LOCK;
    END;

    /* Task: Main Start */
    START: TASK PRIO 20;
        CALL CLS;
        CALL INIT_SYSTEM;
        ACTIVATE TEMP_SENSOR;
        ACTIVATE PRESS_SENSOR;
    END;

    /* Task: Furnace Temperature Sensor */
    TEMP_SENSOR: TASK PRIO 10;
        DCL EV MELDUNG;
        REPEAT
            EV.UHRZEIT = NOW;
            EV.STATUS = 'CORE_TEMP_HIGH';
            CALL LOG_EVENT(EV, 'BF_SENSOR_01');
            /* Delay 2 seconds */
            AFTER 2 SEC RESUME;
        END;
    END;

    /* Task: Operator HMI Display (Consumer) */
    HMI_DISPLAY: TASK PRIO 15;
        DCL READ_PTR FIXED INIT(1);
        REPEAT
            REQUEST FULL_SLOTS;
            REQUEST TERM_LOCK;
            CALL GOTOXY(1, READ_PTR);
            PUT RING_BUF(READ_PTR).UHRZEIT, RING_BUF(READ_PTR).STATUS TO TERM BY T(8), A, SKIP;
            RELEASE TERM_LOCK;

            READ_PTR = READ_PTR + 1;
            IF READ_PTR > 15 THEN READ_PTR = 1; FIN;

            RELEASE EMPTY_SLOTS;
        END;
    END;
MODEND;