# Industrial Event Logger: Blast Furnace Monitoring System
### Academic Project in Univercity & Professional Industrial Implementation

## 1. Project Overview
This project is a high-reliability event logging system implemented in **PEARL** (Process and Experiment Automation Real-time Language). It originated as a laboratory exercise (**Exercise 4**) at **Jade Hochschule**, focused on real-time synchronization and memory management.

I have redesigned and enhanced this project by applying architectural logic from my **13 years of professional experience in the Control Room of the Isfahan Steel Company (ESCO)**. It simulates the real-time data flow of a Blast Furnace monitoring system where multiple sensors report critical telemetry to a centralized HMI (Human Machine Interface).

## 2. Bridging Theory and Industry
In a steel plant, synchronization is a matter of safety and operational continuity. This project demonstrates the practical application of academic real-time concepts:
* **Academic Origin:** Laboratory study on Ringbuffer management and Semaphores.
* **Industrial Application:** Simulating high-speed data acquisition from furnace sensors (Temperature, Pressure) and ensuring zero data loss during high-load periods.

## 3. Technical Features
* **Producer-Consumer Architecture:** Multiple sensor tasks (Producers) feed data into a shared buffer, while an Operator HMI task (Consumer) processes and displays it.
* **Circular Buffer (Ringbuffer):** Implements an efficient fixed-size memory structure for continuous data streams, preventing memory leaks.
* **Semaphore Synchronization:** - `EMPTY_SLOTS` & `FULL_SLOTS`: Managing buffer occupancy to prevent data overflows or empty reads.
    - `BUF_LOCK` & `TERM_LOCK`: Ensuring mutual exclusion during pointer updates and terminal access.
* **Reentrant Design:** The logging procedure is defined as `REENT` to allow multiple sensors to report alarms simultaneously without memory corruption.

## 4. Environment & Execution
The project is designed to run in the **RTOS/UH** environment.
* **Compiler:** PEARL 90.
* **Commands:**
  1. Compile: `p steel_monitor.p > steel_monitor.sr`
  2. Load: `load steel_monitor.sr`
  3. Execute: `START` (Activates the monitoring sequence)

## 5. About the Author
**Rasoul Nasrollahi**
* **Professional Background:** 13 years of experience in Control Room Operations and Industrial Process Control at **Esfahan Steel Company (ESCO)**.
* **Current Status:** Student / Work-Student in the field of Real-time Systems and Automation.

---
*This repository serves as a portfolio piece to demonstrate the transition of deep industrial domain knowledge into modern real-time software engineering.*