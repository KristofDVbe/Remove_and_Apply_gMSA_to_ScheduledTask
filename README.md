# gMSA Scheduled Task Scripts

This repository contains two PowerShell scripts to help manage Scheduled Tasks that use a Group Managed Service Account (gMSA).

It is difficult to edit a Scheduled Task when it is configured to run as a gMSA. These scripts simplify the process by allowing you to temporarily switch the task's user to `SYSTEM`, make your changes, and then switch it back to the gMSA.

## Scripts

*   `Remove_gMSA_of_ScheduledTask.ps1`: Switches the task to run as `SYSTEM` and backs up the original gMSA configuration.
*   `Apply_gMSA_to_ScheduledTask.ps1`: Restores the gMSA configuration to the task.

## Instructions

1.  **Open PowerShell ISE with administrative privileges** (Run as Administrator).
2.  Open both `Remove_gMSA_of_ScheduledTask.ps1` and `Apply_gMSA_to_ScheduledTask.ps1` in the ISE.
3.  **Keep your PowerShell session open** while you are making changes to the scheduled task.

### Part 1: Switch to SYSTEM

1.  In `Remove_gMSA_of_ScheduledTask.ps1`, edit the variables at the top of the script to match your task's details.
2.  Run the script. This will change the task's user to `SYSTEM`.
3.  You can now open the Task Scheduler GUI and make the desired changes to your task.

### Part 2: Restore gMSA

Once you have finished editing the task, you need to restore the gMSA. You have two options:

*   **Option A (Recommended):**
    1.  In `Apply_gMSA_to_ScheduledTask.ps1`, ensure the variables at the top of the script match the ones you used in Part 1.
    2.  Run the script. It will use the state file created by the first script to restore the gMSA.

*   **Option B:**
    1.  If the state file is not available, you can explicitly provide the gMSA user name.
    2.  In `Apply_gMSA_to_ScheduledTask.ps1`, set the `$GmsaUser` variable to the gMSA account name (e.g., `'DOMAIN\gmsa_account$'`).
    3.  Run the script.
