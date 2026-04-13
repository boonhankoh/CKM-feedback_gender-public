## Manuscript title: The signals we give: Performance feedback, gender, and competition
**Author(s): Alexander Coutts, Boon Han Koh, Zahra Murad**

---

### 1. Overview
This document provides information on the files available in the replication package.

There are 3 main folders:

1. `oTree` contains the .zip file for the oTree software used to conduct the experiment. 
2. `STATA` contains all the necessary STATA codes and datasets to replicate tables, figures, and in-text tests reported in both the main text of the paper and the online appendix.
3. `LLM` contains the necessary Python script file and dataset used for the LLM text analysis reported in the paper.

---

### 2. Data availability and provenance

This paper relies on data, and all data necessary to reproduce the results of the paper are included. Below is a detailed description of how the data was obtained, allowing to reproduce the dataset.

The dataset used in the paper is generated via online experiments on Prolific using oTree (version `3.4.0`; Python `3.8.11`). Online Appendix E contains the instructions and screenshots used in the experiment. As the experiments were conducted online, there were no additional protocols or verbal instructions that the experimenter used.

---

### 3. Variable dictionaries

The STATA folder contain DO files which label the variable names and values, including providing informative descriptions of the core variables that are used in the analysis. As such, the user can open the corresponding cleaned `.dta` files and use the command `desc` to obtain the variable dictionaries.

---

### 4. Computational requirements

`STATA 19` is used for all codes contained in the STATA folder. Additional packages need to be installed in order to run the `esttab` and `domin` commands. Use `ssc install …` to install these packages.

Python `3.8.11` and oTree version `3.4.0` are used to run the oTree software.

Python `3.14.2` is used to run the Python script for the LLM analysis (in the LLM folder). The LLM model used is `claude-opus-4-1-20250805`. The user will need to provide their own API for the Claude model.

---

### 5. Programs/Code

Note: In the experiment, we label advisors as managers and advisees as workers. Hence, to be consistent with the experimental protocols, all replication files use the terms manager and worker.

#### a. oTree
The code should be saved in a separate folder and run as a PyCharm project. The virtual environment uses Python `3.8.11` as the interpreter, which will then install the appropriate oTree and related packages accordingly.

Type `otree devserver` in the command line to begin running the oTree software.

Note that mock-up datasets have been used (in place of actual datasets) as Prolific IDs are removed from all replication packages. In the main experiment, participants returning to Part 2 of the advisee study were required to enter their Prolific IDs. In order to ensure that the program runs, when running Advisee Part 2 of the main experiment, please use any of the following IDs as participant IDs:

 `mmmmmmmmmmmmmmmmmmmmmmmm`<br>
 `aaaaaaaaaaaaaaaaaaaaaaaa`<br>
 `cccccccccccccccccccccccc`<br>
 `yyyyyyyyyyyyyyyyyyyyyyyy`

#### b. STATA
All necessary DO files are contained in the `2-doFiles` folder. The `1-RawData` folder contains all raw datasets that have been merged, with Prolific IDs removed. All the files for the main experiment and follow-up experiment are labelled `main` and `follow_up`, respectively.

For each experiment (`main` and `follow_up`), there are separate datasets for **managers (advisors in the paper)** and **workers (advisees in the paper)**, and the cleaning files process both participant types.

The two cleaning DO files are:
- `cl-main-clean.do`
- `cl-follow_up-clean.do`

These are the core cleaning files and must be run first. Each file:
- Loads the corresponding merged raw datasets from `1-RawData`
- Cleans both the manager and worker data for that experiment
- Saves the cleaned datasets in the `Data` folder (which will be created if it does not yet exist)

The `cl-*-label_manager.do` and `cl-*-label_worker.do` files assign variable labels separately for **managers** and **workers** (see note 3 above on variable dictionaries). These files are automatically called by the corresponding `cl-*-clean`.do file and should **not** be executed independently.

After running the cleaning files, the cleaned datasets are used by the analysis files (all labelled `an-*`) to generate the figures, tables, and in-text test statistics reported in both the main text and the online appendix.

In all the DO files, the user will need to change the directory accordingly in the following line at the beginning of the file:

`global path "..."`
	
Replace `"..."` with the full local path to the project folder. All DO files rely on this path.

The analysis DO files will generate figures, tables, and log files in the respective folders (which will be created if not yet already there). 
	
#### c. LLM

The classify.py file is the main script used to conduct the LLM analysis. The LLM model used is `claude-opus-4-1-20250805`. To be able to execute the code, the user will first need to provide their own API for the Claude model in the script, at the beginning of the file.
